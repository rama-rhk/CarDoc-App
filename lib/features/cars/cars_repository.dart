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
    final row = await _client.from('cars').select().eq('id', id).maybeSingle();
    return row == null ? null : Car.fromJson(row);
  });

  /// All of the user's cars, oldest first (Settings, FR-12).
  Future<List<Car>> fetchCars() => _guard(() async {
    final rows = await _client
        .from('cars')
        .select()
        .eq('user_id', _userId)
        .order('created_at');
    return rows.map(Car.fromJson).toList();
  });

  /// FR-12: one field holds the active car, so only one can be active.
  Future<void> setActiveCar(String carId) => _guard(() async {
    await _client
        .from('profiles')
        .update({'active_car_id': carId})
        .eq('id', _userId);
  });

  /// Edit a car from Settings (approved 8 Dec).
  Future<void> updateCar(String carId, NewCar car) => _guard(() async {
    await _client.from('cars').update(car.toInsert(_userId)).eq('id', carId);
  });

  /// Deletes a car with its records and reminders (on delete cascade). When
  /// it was the active one the database clears the field, and another car,
  /// if any, becomes active (FR-12).
  Future<void> deleteCar(String carId) => _guard(() async {
    await _client.from('cars').delete().eq('id', carId);
    final profile = await _client
        .from('profiles')
        .select('active_car_id')
        .eq('id', _userId)
        .maybeSingle();
    if (profile?['active_car_id'] != null) return;
    final next = await _client
        .from('cars')
        .select('id')
        .eq('user_id', _userId)
        .order('created_at')
        .limit(1)
        .maybeSingle();
    if (next != null) {
      await _client
          .from('profiles')
          .update({'active_car_id': next['id']})
          .eq('id', _userId);
    }
  });

  /// FR-13: update the odometer from the car card.
  Future<void> updateOdometer(String carId, int km) => _guard(() async {
    await _client.from('cars').update({'odometer_km': km}).eq('id', carId);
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
