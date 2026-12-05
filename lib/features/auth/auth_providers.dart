import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(Supabase.instance.client),
);

/// The signed-in user's name from `profiles`. Refreshed after sign-in.
final fullNameProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(authRepositoryProvider).fetchFullName(),
);
