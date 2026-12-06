import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'car.dart';
import 'cars_repository.dart';

final carsRepositoryProvider = Provider<CarsRepository>(
  (ref) => CarsRepository(Supabase.instance.client),
);

/// The active car (profiles.active_car_id). Invalidate after adding a car.
final activeCarProvider = FutureProvider.autoDispose<Car?>(
  (ref) => ref.watch(carsRepositoryProvider).fetchActiveCar(),
);
