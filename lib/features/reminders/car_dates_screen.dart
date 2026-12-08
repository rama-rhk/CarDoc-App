import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_messages.dart';
import '../cars/car.dart';
import '../cars/cars_repository.dart';
import 'date_field.dart';
import 'reminder_summary.dart';
import 'reminders_providers.dart';

/// Screen 4b, approved 8 Dec: optional dates for the five reminders, shown
/// after a car is saved (FR-16, FR-17).
class CarDatesScreen extends ConsumerStatefulWidget {
  const CarDatesScreen({super.key, required this.car});
  final Car car;

  static const order = [
    ReminderType.registration,
    ReminderType.inspection,
    ReminderType.insurance,
    ReminderType.maintenance,
    ReminderType.drivingLicense,
  ];

  @override
  ConsumerState<CarDatesScreen> createState() => _CarDatesScreenState();
}

class _CarDatesScreenState extends ConsumerState<CarDatesScreen> {
  late final Map<ReminderType, DateTime?> _dates = {
    for (final t in CarDatesScreen.order) t: null,
    ReminderType.registration: widget.car.registrationExpiry,
  };
  bool _saving = false;

  bool get _anyDate => _dates.values.any((d) => d != null);

  void _later() => context.go(Routes.home);

  Future<void> _save(bool showLicense) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final reminders = [
      for (final MapEntry(key: type, value: date) in _dates.entries)
        if (date != null &&
            (type != ReminderType.drivingLicense || showLicense))
          Reminder(carId: widget.car.id, type: type, dueDate: date),
    ];
    setState(() => _saving = true);
    try {
      await ref.read(remindersRepositoryProvider).saveAll(reminders);
      // Asked here, where the reason is clear (FR-19).
      await ref
          .read(notificationsServiceProvider)
          .requestPermission()
          .catchError((_) => false);
      await ref.read(reminderSyncProvider).changed();
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.datesSaved)));
      context.go(Routes.home);
    } on CarsError catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The license belongs to the user: hidden if already recorded.
    final showLicense = !(ref.watch(hasLicenseProvider).value ?? false);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _later();
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              Text(
                l10n.carDatesTitle,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.carDatesIntro,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.slate,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
              for (final type in CarDatesScreen.order)
                if (type != ReminderType.drivingLicense || showLicense) ...[
                  DateField(
                    label: _label(l10n, type),
                    value: _dates[type],
                    help: type == ReminderType.maintenance
                        ? l10n.maintenanceDateHelp
                        : null,
                    onChanged: (d) => setState(() => _dates[type] = d),
                  ),
                  const SizedBox(height: 16),
                ],
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
                onPressed: _anyDate && !_saving
                    ? () => _save(showLicense)
                    : null,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.white,
                        ),
                      )
                    : Text(l10n.saveDates),
              ),
              const SizedBox(height: 10),
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _saving ? null : _later,
                child: Text(l10n.later),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _label(AppLocalizations l10n, ReminderType type) =>
      switch (type) {
        ReminderType.registration => l10n.dateRegistration,
        ReminderType.inspection => l10n.dateInspection,
        ReminderType.insurance => l10n.dateInsurance,
        ReminderType.maintenance => l10n.dateMaintenance,
        ReminderType.drivingLicense => l10n.dateLicense,
      };
}

/// Exposed for the reminder form, which uses the same field names.
String reminderDateLabel(AppLocalizations l10n, ReminderType type) =>
    _CarDatesScreenState._label(l10n, type);
