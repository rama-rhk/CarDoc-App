import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_messages.dart';
import '../cars/car.dart';
import '../cars/cars_providers.dart';
import '../cars/cars_repository.dart';
import 'maintenance_form.dart';
import 'maintenance_providers.dart';
import 'maintenance_record.dart';
import 'maintenance_texts.dart';

/// Screen 7: the active car's maintenance log, newest first (FR-14, FR-15).
class MaintenanceScreen extends ConsumerWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final car = ref.watch(activeCarProvider);
    final active = car.value;
    return Scaffold(
      floatingActionButton: active == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _add(context, ref, active),
              icon: const Icon(Icons.add),
              label: Text(l10n.addMaintenance),
            ),
      body: SafeArea(
        child: car.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _Centered(
            e is CarsError ? e.failure.message(l10n) : l10n.errorGeneric,
          ),
          data: (car) =>
              car == null ? _Centered(l10n.noCarTitle) : _Log(car: car),
        ),
      ),
    );
  }

  static Future<void> _add(BuildContext context, WidgetRef ref, Car car) async {
    final record = await showMaintenanceForm(context, carId: car.id);
    if (record != null && context.mounted) {
      await _save(context, ref, record);
    }
  }
}

Future<void> _save(
  BuildContext context,
  WidgetRef ref,
  MaintenanceRecord record,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(maintenanceRepositoryProvider).save(record);
    ref.invalidate(maintenanceRecordsProvider(record.carId));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.maintenanceSaved)));
  } on CarsError catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
  }
}

class _Centered extends StatelessWidget {
  const _Centered(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

class _Log extends ConsumerWidget {
  const _Log({required this.car});
  final Car car;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final records = ref.watch(maintenanceRecordsProvider(car.id));
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(maintenanceRecordsProvider(car.id));
        await ref
            .read(maintenanceRecordsProvider(car.id).future)
            .catchError((_) => <MaintenanceRecord>[]);
      },
      child: ListView(
        // Room at the bottom for the add button.
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
        children: [
          Text(
            l10n.navMaintenance,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          Text(
            '${car.make} ${car.model}',
            style: const TextStyle(fontSize: 14, color: AppColors.slate),
          ),
          const SizedBox(height: 16),
          ...records.when(
            loading: () => const [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (e, _) => [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  e is CarsError ? e.failure.message(l10n) : l10n.errorGeneric,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            data: (list) => list.isEmpty
                ? [const _Empty()]
                : [
                    for (final r in MaintenanceRecord.newestFirst(list))
                      _RecordTile(record: r),
                  ],
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
      decoration: BoxDecoration(
        color: AppColors.skyLight,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.assignment_outlined,
            size: 56,
            color: AppColors.skyMuted,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.maintenanceEmptyTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.maintenanceEmptyBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.slate,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

enum _Action { edit, delete }

class _RecordTile extends ConsumerWidget {
  const _RecordTile({required this.record});
  final MaintenanceRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final r = record;
    final km = r.odometerKm;
    final details = [
      DateFormat.yMMMd(locale).format(r.serviceDate),
      if (km != null)
        l10n.odometerValue(NumberFormat.decimalPattern(locale).format(km)),
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sky),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.skyLight,
              shape: BoxShape.circle,
            ),
            child: Icon(_icon(r.type), size: 20, color: AppColors.royal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.type.label(l10n),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  details,
                  style: const TextStyle(fontSize: 14, color: AppColors.slate),
                ),
                if (r.notes != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    r.notes!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.slateDark,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<_Action>(
            tooltip: l10n.moreOptions,
            icon: const Icon(Icons.more_vert, color: AppColors.slate),
            onSelected: (a) => _act(context, ref, a),
            itemBuilder: (_) => [
              PopupMenuItem(value: _Action.edit, child: Text(l10n.edit)),
              PopupMenuItem(value: _Action.delete, child: Text(l10n.delete)),
            ],
          ),
        ],
      ),
    );
  }

  static IconData _icon(MaintenanceType t) => switch (t) {
    MaintenanceType.oilChange => Icons.oil_barrel_outlined,
    MaintenanceType.tires => Icons.tire_repair,
    MaintenanceType.brakes => Icons.album_outlined,
    MaintenanceType.battery => Icons.battery_charging_full,
    MaintenanceType.ac => Icons.ac_unit,
    MaintenanceType.periodicService => Icons.build_outlined,
    MaintenanceType.other => Icons.more_horiz,
  };

  Future<void> _act(BuildContext context, WidgetRef ref, _Action a) async {
    final l10n = AppLocalizations.of(context);
    if (a == _Action.edit) {
      final edited = await showMaintenanceForm(
        context,
        carId: record.carId,
        record: record,
      );
      if (edited != null && context.mounted) await _save(context, ref, edited);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.deleteMaintenanceTitle),
        content: Text(l10n.deleteMaintenanceBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.overdueText,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(maintenanceRepositoryProvider).delete(record.id!);
      ref.invalidate(maintenanceRecordsProvider(record.carId));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.maintenanceDeleted)));
    } on CarsError catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
    }
  }
}
