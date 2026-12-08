import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_repository.dart' show AuthFailure;
import '../cars/cars_repository.dart' show CarsError;
import 'reminder_summary.dart';

/// Reads and writes the `reminders` table (RLS: only the user's own rows,
/// and car_id must be one of the user's cars).
class RemindersRepository {
  RemindersRepository(this._client);
  final SupabaseClient _client;

  String get _userId => _client.auth.currentUser!.id;

  static const _columns =
      'id, car_id, type, due_date, notify_days_before, cars(make, model)';

  /// Open reminders of a car, plus the user's driving license (FR-16).
  Future<List<Reminder>> fetchForCar(String carId) => _guard(() async {
    final rows = await _client
        .from('reminders')
        .select(_columns)
        .eq('is_done', false)
        .or('car_id.eq.$carId,car_id.is.null')
        .order('due_date');
    return _parse(rows);
  });

  /// Every open reminder of the user, on all cars (for notifications).
  Future<List<Reminder>> fetchAllOpen() => _guard(() async {
    final rows = await _client
        .from('reminders')
        .select(_columns)
        .eq('is_done', false)
        .order('due_date');
    return _parse(rows);
  });

  /// Whether the user already has a driving-license reminder, open or done.
  Future<bool> hasLicense() => _guard(() async {
    final row = await _licenseRow();
    return row != null;
  });

  /// Adds or updates one reminder.
  Future<void> save(Reminder r) => saveAll([r]);

  /// Adds or updates reminders. The driving license is unique per user, so a
  /// new one reuses the existing row (even a done one).
  Future<void> saveAll(List<Reminder> reminders) => _guard(() async {
    for (final r in reminders) {
      var id = r.id;
      if (id == null && r.type == ReminderType.drivingLicense) {
        id = (await _licenseRow())?['id'] as String?;
      }
      final values = {
        'user_id': _userId,
        'car_id': r.type == ReminderType.drivingLicense ? null : r.carId,
        'type': r.type.db,
        'due_date': dateOnly(r.dueDate),
        'notify_days_before': r.notifyDaysBefore,
        'is_done': false,
      };
      if (id == null) {
        await _client.from('reminders').insert(values);
      } else {
        await _client.from('reminders').update(values).eq('id', id);
      }
    }
  });

  Future<void> markDone(String id) => _guard(() async {
    await _client.from('reminders').update({'is_done': true}).eq('id', id);
  });

  Future<void> delete(String id) => _guard(() async {
    await _client.from('reminders').delete().eq('id', id);
  });

  Future<Map<String, dynamic>?> _licenseRow() => _client
      .from('reminders')
      .select('id')
      .eq('type', ReminderType.drivingLicense.db)
      .maybeSingle();

  static List<Reminder> _parse(List<Map<String, dynamic>> rows) =>
      rows.map(Reminder.fromJson).whereType<Reminder>().toList();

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

/// YYYY-MM-DD for a `date` column.
String dateOnly(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
