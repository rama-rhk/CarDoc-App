/// Reminders as read for the home card, and the "most important one"
/// summary (SPEC §3 car card, FR-16, FR-18).
library;

enum ReminderType {
  maintenance('maintenance'),
  registration('registration'),
  inspection('inspection'),
  insurance('insurance'),
  drivingLicense('driving_license');

  const ReminderType(this.db);
  final String db;

  static ReminderType? fromDb(String? v) =>
      values.where((t) => t.db == v).firstOrNull;
}

/// FR-18: overdue, soon (within 30 days), or later.
enum ReminderStatus { overdue, soon, later }

class Reminder {
  const Reminder({
    this.id,
    this.carId,
    required this.type,
    required this.dueDate,
    this.notifyDaysBefore = defaultNotifyDays,
    this.carName,
  });

  /// Null for a reminder not saved yet.
  final String? id;

  /// Null for the driving license (FR-16: it belongs to the user).
  final String? carId;
  final ReminderType type;
  final DateTime dueDate;
  final int notifyDaysBefore;

  /// "Make model" of the car, read with the reminder for notification text.
  final String? carName;

  static const defaultNotifyDays = 7;

  /// The "notify before" choices on the reminder form (days).
  static const notifyChoices = [1, 3, 7, 14, 30];

  static Reminder? fromJson(Map<String, dynamic> j) {
    final type = ReminderType.fromDb(j['type'] as String?);
    final due = DateTime.tryParse(j['due_date'] as String? ?? '');
    if (type == null || due == null) return null;
    final car = j['cars'];
    return Reminder(
      id: j['id'] as String?,
      carId: j['car_id'] as String?,
      type: type,
      dueDate: due,
      notifyDaysBefore: (j['notify_days_before'] as int?) ?? defaultNotifyDays,
      carName: car is Map ? '${car['make']} ${car['model']}' : null,
    );
  }

  Reminder copyWith({
    ReminderType? type,
    DateTime? dueDate,
    int? notifyDaysBefore,
  }) => Reminder(
    id: id,
    carId: carId,
    type: type ?? this.type,
    dueDate: dueDate ?? this.dueDate,
    notifyDaysBefore: notifyDaysBefore ?? this.notifyDaysBefore,
    carName: carName,
  );

  /// Whole days from [today] to the due date (negative when overdue).
  int daysLeft(DateTime today) => DateTime.utc(
    dueDate.year,
    dueDate.month,
    dueDate.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

  ReminderStatus status(DateTime today) {
    final d = daysLeft(today);
    if (d < 0) return ReminderStatus.overdue;
    if (d <= soonDays) return ReminderStatus.soon;
    return ReminderStatus.later;
  }

  static const soonDays = 30;
}

/// What the reminders slot on the car card shows.
class ReminderSummary {
  const ReminderSummary({this.top, this.more = 0});

  /// The most overdue reminder, else the nearest soon one. Null = all on time.
  final Reminder? top;

  /// How many other overdue or soon reminders there are ("+N").
  final int more;

  factory ReminderSummary.of(Iterable<Reminder> reminders, DateTime today) {
    final urgent =
        reminders.where((r) => r.status(today) != ReminderStatus.later).toList()
          // Earliest due first: the most overdue, then the nearest.
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    if (urgent.isEmpty) return const ReminderSummary();
    return ReminderSummary(top: urgent.first, more: urgent.length - 1);
  }
}
