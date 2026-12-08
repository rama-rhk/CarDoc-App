import '../../core/l10n/app_localizations.dart';
import 'reminder_summary.dart';

extension ReminderTypeLabel on ReminderType {
  String label(AppLocalizations l10n) => switch (this) {
    ReminderType.maintenance => l10n.reminderMaintenance,
    ReminderType.registration => l10n.reminderRegistration,
    ReminderType.inspection => l10n.reminderInspection,
    ReminderType.insurance => l10n.reminderInsurance,
    ReminderType.drivingLicense => l10n.reminderLicense,
  };
}

/// "in 5 days", "today" or "3 days overdue".
String dueText(AppLocalizations l10n, Reminder r, DateTime today) {
  final d = r.daysLeft(today);
  return d < 0 ? l10n.reminderOverdue(-d) : l10n.reminderDueIn(d);
}

/// "a week before", "3 days before"...
String notifyBeforeText(AppLocalizations l10n, int days) => switch (days) {
  1 => l10n.notifyBefore1,
  7 => l10n.notifyBefore7,
  14 => l10n.notifyBefore14,
  30 => l10n.notifyBefore30,
  _ => l10n.notifyBeforeDays(days),
};

String notificationTitle(AppLocalizations l10n, Reminder r) => r.carName == null
    ? r.type.label(l10n)
    : '${r.type.label(l10n)} · ${r.carName}';

String notificationBody(AppLocalizations l10n, Reminder r, bool onDueDay) =>
    onDueDay
    ? l10n.notificationDueToday
    : l10n.notificationDueIn(l10n.reminderDueIn(r.notifyDaysBefore));
