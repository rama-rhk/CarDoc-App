import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/open_url.dart';
import '../../core/widgets/app_back_button.dart';
import '../auth/auth_messages.dart';
import '../cars/car.dart';
import '../cars/cars_providers.dart';
import '../cars/cars_repository.dart';
import '../maintenance/maintenance_form.dart';
import '../maintenance/maintenance_providers.dart';
import 'car_dates_screen.dart';
import 'reminder_editor.dart';
import 'reminder_summary.dart';
import 'reminder_texts.dart';
import 'reminders_providers.dart';

/// FR-20 official links (no data exchange, approved 5 Dec).
abstract final class OfficialLinks {
  static final absher = Uri.parse('https://www.absher.sa');
  static final inspection = Uri.parse('https://pti.saso.gov.sa');
}

/// Screen 8: the active car's reminders by status, the official buttons,
/// add / edit / done / delete, and the types not recorded yet (FR-16..21).
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key, this.open = openExternally});
  final UrlOpener open;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final car = ref.watch(activeCarProvider);
    return Scaffold(
      body: SafeArea(
        child: car.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _Message(
            e is CarsError ? e.failure.message(l10n) : l10n.errorGeneric,
          ),
          data: (car) => car == null
              ? _Message(l10n.noCarTitle)
              : _CarReminders(car: car, open: open),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppBackButton(),
      ),
      const SizedBox(height: 60),
      Text(text, textAlign: TextAlign.center),
    ],
  );
}

class _CarReminders extends ConsumerWidget {
  const _CarReminders({required this.car, required this.open});
  final Car car;
  final UrlOpener open;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = DateTime.now();
    final reminders = ref.watch(carRemindersProvider(car.id));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(carRemindersProvider(car.id));
        ref.invalidate(notificationsEnabledProvider);
        await ref
            .read(carRemindersProvider(car.id).future)
            .catchError((_) => <Reminder>[]);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Row(
            children: [
              const AppBackButton(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.remindersLabel,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${car.make} ${car.model}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.slate,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _NotificationsNote(),
          ...reminders.when(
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
            data: (list) => _sections(context, l10n, list, today),
          ),
        ],
      ),
    );
  }

  List<Widget> _sections(
    BuildContext context,
    AppLocalizations l10n,
    List<Reminder> list,
    DateTime today,
  ) {
    final byStatus = {
      for (final s in ReminderStatus.values)
        s: list.where((r) => r.status(today) == s).toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate)),
    };
    final missing = CarDatesScreen.order
        .where((t) => !list.any((r) => r.type == t))
        .toList();
    return [
      if (list.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Text(
            l10n.remindersEmpty,
            style: const TextStyle(fontSize: 15, color: AppColors.slate),
          ),
        ),
      for (final s in ReminderStatus.values)
        if (byStatus[s]!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _SectionTitle(_statusTitle(l10n, s)),
          for (final r in byStatus[s]!)
            _ReminderTile(reminder: r, car: car, today: today, open: open),
        ],
      if (missing.isNotEmpty) ...[
        const SizedBox(height: 12),
        _SectionTitle(l10n.remindersMissing),
        for (final t in missing) _MissingTile(type: t, car: car),
      ],
    ];
  }

  static String _statusTitle(AppLocalizations l10n, ReminderStatus s) =>
      switch (s) {
        ReminderStatus.overdue => l10n.statusOverdue,
        ReminderStatus.soon => l10n.statusSoon,
        ReminderStatus.later => l10n.statusLater,
      };
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.slateDark,
        ),
      ),
    ),
  );
}

/// Saves a reminder, asks for notifications (FR-19), refreshes everything.
Future<void> _saveReminder(
  BuildContext context,
  WidgetRef ref,
  Reminder edited,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(remindersRepositoryProvider).save(edited);
    await ref
        .read(notificationsServiceProvider)
        .requestPermission()
        .catchError((_) => false);
    ref.invalidate(notificationsEnabledProvider);
    await ref.read(reminderSyncProvider).changed();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.reminderSaved)));
  } on CarsError catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
  }
}

enum _Action { edit, done, delete }

class _ReminderTile extends ConsumerWidget {
  const _ReminderTile({
    required this.reminder,
    required this.car,
    required this.today,
    required this.open,
  });
  final Reminder reminder;
  final Car car;
  final DateTime today;
  final UrlOpener open;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final r = reminder;
    final (dot, text) = switch (r.status(today)) {
      ReminderStatus.overdue => (AppColors.overdueDot, AppColors.overdueText),
      ReminderStatus.soon => (AppColors.soonDot, AppColors.soonText),
      ReminderStatus.later => (AppColors.onTimeDot, AppColors.onTimeText),
    };
    final official = _officialButton(context, l10n, r.type);
    // FR-21: the registration is renewed from the owner's Absher account.
    final notOwner =
        r.type == ReminderType.registration &&
        car.relationship != CarRelationship.owner;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sky),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  r.type.label(l10n),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              PopupMenuButton<_Action>(
                tooltip: l10n.moreOptions,
                icon: const Icon(Icons.more_vert, color: AppColors.slate),
                onSelected: (a) => _act(context, ref, a),
                itemBuilder: (_) => [
                  PopupMenuItem(value: _Action.edit, child: Text(l10n.edit)),
                  PopupMenuItem(
                    value: _Action.done,
                    child: Text(l10n.markDone),
                  ),
                  PopupMenuItem(
                    value: _Action.delete,
                    child: Text(l10n.delete),
                  ),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 20, end: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${DateFormat.yMMMd(locale).format(r.dueDate)} · '
                  '${dueText(l10n, r, today)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: text,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_none,
                      size: 16,
                      color: AppColors.slate,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        l10n.notifyBeforeValue(
                          notifyBeforeText(l10n, r.notifyDaysBefore),
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.slate,
                        ),
                      ),
                    ),
                  ],
                ),
                if (notOwner) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.registrationNotOwner,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.slateDark,
                      height: 1.5,
                    ),
                  ),
                ],
                if (official != null) ...[const SizedBox(height: 10), official],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget? _officialButton(
    BuildContext context,
    AppLocalizations l10n,
    ReminderType type,
  ) {
    final (label, icon, onTap) = switch (type) {
      ReminderType.registration => (
        l10n.openAbsher,
        Icons.open_in_new,
        () => _openLink(context, OfficialLinks.absher),
      ),
      ReminderType.inspection => (
        l10n.bookInspection,
        Icons.open_in_new,
        () => _openLink(context, OfficialLinks.inspection),
      ),
      ReminderType.maintenance => (
        l10n.findWorkshops,
        Icons.location_on_outlined,
        () => context.go(Routes.workshops),
      ),
      _ => (null, null, null),
    };
    if (label == null) return null;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: AppColors.navy,
        side: const BorderSide(color: AppColors.skyMuted),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }

  Future<void> _openLink(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    if (!await open(uri)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.cannotOpenOnDevice)));
    }
  }

  Future<void> _act(BuildContext context, WidgetRef ref, _Action a) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(remindersRepositoryProvider);
    final id = reminder.id!;
    switch (a) {
      case _Action.edit:
        final edited = await showReminderEditor(context, reminder);
        if (edited != null && context.mounted) {
          await _saveReminder(context, ref, edited);
        }
        return;
      case _Action.done when reminder.type == ReminderType.maintenance:
        await _completeMaintenance(context, ref);
        return;
      case _Action.done:
      case _Action.delete:
        if (a == _Action.delete) {
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(l10n.deleteReminderTitle),
              content: Text(l10n.deleteReminderBody),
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
        }
        try {
          if (a == _Action.done) {
            await repo.markDone(id);
          } else {
            await repo.delete(id);
          }
          await ref.read(reminderSyncProvider).changed();
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  a == _Action.done
                      ? l10n.reminderMarkedDone
                      : l10n.reminderDeleted,
                ),
              ),
            );
        } on CarsError catch (e) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
        }
    }
  }
}

/// Approved 8 Dec: a done maintenance reminder becomes a maintenance record.
/// The form opens prefilled (today, the car's mileage); the type is chosen
/// by the user. Cancel changes nothing. Then: add the next date?
extension on _ReminderTile {
  Future<void> _completeMaintenance(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final record = await showMaintenanceForm(
      context,
      carId: car.id,
      initialOdometerKm: car.odometerKm,
      title: l10n.completeMaintenanceTitle,
    );
    if (record == null || !context.mounted) return;
    try {
      await ref.read(maintenanceRepositoryProvider).save(record);
      ref.invalidate(maintenanceRecordsProvider(car.id));
      await ref.read(remindersRepositoryProvider).markDone(reminder.id!);
      await ref.read(reminderSyncProvider).changed();
    } on CarsError catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.failure.message(l10n))));
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.maintenanceAddedToLog)));
    if (!context.mounted) return;

    final next = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.nextMaintenanceTitle),
        content: Text(l10n.nextMaintenanceBody),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.later),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.addDate),
          ),
        ],
      ),
    );
    if (next != true || !context.mounted) return;
    final added = await showReminderEditor(
      context,
      Reminder(
        carId: car.id,
        type: ReminderType.maintenance,
        dueDate: DateTime.now(),
      ),
    );
    if (added != null && context.mounted) {
      await _saveReminder(context, ref, added);
    }
  }
}

class _MissingTile extends ConsumerWidget {
  const _MissingTile({required this.type, required this.car});
  final ReminderType type;
  final Car car;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.skyLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              type.label(l10n),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () async {
              final added = await showReminderEditor(
                context,
                Reminder(carId: car.id, type: type, dueDate: DateTime.now()),
              );
              if (added != null && context.mounted) {
                await _saveReminder(context, ref, added);
              }
            },
            icon: const Icon(Icons.add, size: 20),
            label: Text(l10n.addDate),
          ),
        ],
      ),
    );
  }
}

/// Shown when notifications are off: reminders would arrive silently.
class _NotificationsNote extends ConsumerWidget {
  const _NotificationsNote();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(notificationsEnabledProvider).value ?? true;
    if (enabled) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.noticeBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.noticeBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.notificationsOff,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final ok = await ref
                  .read(notificationsServiceProvider)
                  .requestPermission()
                  .catchError((_) => false);
              ref.invalidate(notificationsEnabledProvider);
              if (ok) {
                await ref.read(reminderSyncProvider).sync();
              } else {
                // Android stops asking after a refusal: only device settings.
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text(l10n.notificationsFromSettings)),
                  );
              }
            },
            child: Text(l10n.allowNotifications),
          ),
        ],
      ),
    );
  }
}
