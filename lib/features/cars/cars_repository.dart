import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_repository.dart' show AuthFailure;
import 'car.dart';

class CarsError implements Exception {
  const CarsError(this.failure);
  final AuthFailure failure;
}

/// Reads and writes the `cars` table (RLS: only the user's own cars).
class CarsRepository {
  CarsRepository(this._client);
  final SupabaseClient _client;

  String get _userId => _client.auth.currentUser!.id;

  /// Saves a new car. The database makes the first car active (FR-12).
  Future<Car> addCar(NewCar car) => _guard(() async {
        final row = await _client
            .from('cars')
            .insert(car.toInsert(_userId))
            .select()
            .single();
        return Car.fromJson(row);
      });

  /// The car in profiles.active_car_id, or null when there is none.
  Future<Car?> fetchActiveCar() => _guard(() async {
        final profile = await _client
            .from('profiles')
            .select('active_car_id')
            .eq('id', _userId)
            .maybeSingle();
        final id = profile?['active_car_id'] as String?;
        if (id == null) return null;
        final row =
            await _client.from('cars').select().eq('id', id).maybeSingle();
        return row == null ? null : Car.fromJson(row);
      });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(const Duration(seconds: 20));
    } on SocketException {
      throw const CarsError(AuthFailure.noInternet);
    } on TimeoutException {
      throw const CarsError(AuthFailure.noInternet);
    } on CarsError {
      rethrow;
    } catch (_) {
      throw const CarsError(AuthFailure.generic);
    }
  }
}
