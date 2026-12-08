import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'car.dart';
import 'cars_repository.dart';
import 'istimara_reader.dart';

final istimaraReaderProvider = Provider<IstimaraReader>(
  (ref) => IstimaraReader(Supabase.instance.client),
);

final carsRepositoryProvider = Provider<CarsRepository>(
  (ref) => CarsRepository(Supabase.instance.client),
);

/// All of the user's cars (Settings).
final carsListProvider = FutureProvider.autoDispose<List<Car>>(
  (ref) => ref.watch(carsRepositoryProvider).fetchCars(),
);

/// The active car (profiles.active_car_id). Invalidate after adding a car.
final activeCarProvider = FutureProvider.autoDispose<Car?>(
  (ref) => ref.watch(carsRepositoryProvider).fetchActiveCar(),
);
