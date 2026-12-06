import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_providers.dart';
import '../cars/car.dart';
import '../cars/cars_providers.dart';
import '../cars/cars_repository.dart';

/// TEMPORARY: only to test sign-in (FR-03) and adding a car (FR-06, FR-12).
/// Replaced by the real Home screen (screen 5) in a later step.
class HomePlaceholderScreen extends ConsumerWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(fullNameProvider).value ?? '';
    final activeCar = ref.watch(activeCarProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(
                l10n.homeGreeting(name),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.homePlaceholder,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: AppColors.slate),
              ),
              Expanded(
                child: Center(
                  child: activeCar.when(
                    loading: () => const CircularProgressIndicator(),
                    error: (e, _) => Text(
                      e is CarsError
                          ? e.failure.message(l10n)
                          : l10n.errorGeneric,
                      textAlign: TextAlign.center,
                    ),
                    data: (car) => car == null
                        ? _NoCar(l10n: l10n)
                        : _CarSummary(car: car, l10n: l10n),
                  ),
                ),
              ),
              OutlinedButton(
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
                child: Text(l10n.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// SPEC §3 special case: no car added yet.
class _NoCar extends StatelessWidget {
  const _NoCar({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.directions_car_outlined,
            size: 64, color: AppColors.skyMuted),
        const SizedBox(height: 16),
        Text(
          l10n.noCarTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => context.push(Routes.addCar),
          child: Text(l10n.addCar),
        ),
      ],
    );
  }
}

class _CarSummary extends StatelessWidget {
  const _CarSummary({required this.car, required this.l10n});
  final Car car;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final image = car.imageAsset;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.activeCar,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.slate),
        ),
        const SizedBox(height: 6),
        Text(
          '${car.make} ${car.model}${car.year == null ? '' : ' ${car.year}'}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        if (image != null) ...[
          const SizedBox(height: 12),
          Image.asset(image, height: 140, fit: BoxFit.contain),
        ],
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () => context.push(Routes.addCar),
          child: Text(l10n.addAnotherCar),
        ),
      ],
    );
  }
}
