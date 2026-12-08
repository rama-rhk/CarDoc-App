import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'maintenance_record.dart';
import 'maintenance_repository.dart';

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>(
  (ref) => MaintenanceRepository(Supabase.instance.client),
);

/// The maintenance log of a car, newest first (FR-15).
final maintenanceRecordsProvider = FutureProvider.autoDispose
    .family<List<MaintenanceRecord>, String>(
      (ref, carId) =>
          ref.watch(maintenanceRepositoryProvider).fetchForCar(carId),
    );
