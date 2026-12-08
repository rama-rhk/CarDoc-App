import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_repository.dart' show AuthFailure;
import '../cars/cars_repository.dart' show CarsError;
import '../reminders/reminders_repository.dart' show dateOnly;
import 'maintenance_record.dart';

/// Reads and writes `maintenance_records` (RLS: only the user's own rows,
/// on a car the user owns).
class MaintenanceRepository {
  MaintenanceRepository(this._client);
  final SupabaseClient _client;

  String get _userId => _client.auth.currentUser!.id;

  Future<List<MaintenanceRecord>> fetchForCar(String carId) => _guard(() async {
    final rows = await _client
        .from('maintenance_records')
        .select('id, car_id, type, service_date, odometer_km, notes')
        .eq('car_id', carId)
        .order('service_date', ascending: false);
    return rows
        .map(MaintenanceRecord.fromJson)
        .whereType<MaintenanceRecord>()
        .toList();
  });

  /// Adds a record, or updates it when it has an id.
  Future<void> save(MaintenanceRecord r) => _guard(() async {
    final values = {
      'user_id': _userId,
      'car_id': r.carId,
      'type': r.type.db,
      'service_date': dateOnly(r.serviceDate),
      'odometer_km': r.odometerKm,
      'notes': r.notes,
    };
    final id = r.id;
    if (id == null) {
      await _client.from('maintenance_records').insert(values);
    } else {
      await _client.from('maintenance_records').update(values).eq('id', id);
    }
  });

  Future<void> delete(String id) => _guard(() async {
    await _client.from('maintenance_records').delete().eq('id', id);
  });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(const Duration(seconds: 20));
    } on SocketException {
      throw const CarsError(AuthFailure.noInternet);
    } on TimeoutException {
      throw const CarsError(AuthFailure.noInternet);
    } catch (_) {
      throw const CarsError(AuthFailure.generic);
    }
  }
}
