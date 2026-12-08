import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/l10n/app_localizations.dart';
import 'reminder_summary.dart';
import 'reminder_texts.dart';

/// One local notification to schedule (FR-19).
class PlannedNotification {
  const PlannedNotification({
    required this.reminder,
    required this.at,
    required this.onDueDay,
  });

  final Reminder reminder;

  /// Wall-clock time in Saudi Arabia.
  final DateTime at;

  /// True for the due-day notification, false for the "before" one.
  final bool onDueDay;
}

/// Two notifications per reminder, at 9:00: [notifyDaysBefore] days before
/// the due date and on the day itself. Past times are skipped.
List<PlannedNotification> planNotifications(
  List<Reminder> reminders,
  DateTime now,
) {
  const hour = NotificationsService.hour;
  final plan = <PlannedNotification>[];
  for (final r in reminders) {
    final due = DateTime(r.dueDate.year, r.dueDate.month, r.dueDate.day, hour);
    final before = DateTime(
      due.year,
      due.month,
      due.day - r.notifyDaysBefore,
      hour,
    );
    if (r.notifyDaysBefore > 0 && before.isAfter(now)) {
      plan.add(PlannedNotification(reminder: r, at: before, onDueDay: false));
    }
    if (due.isAfter(now)) {
      plan.add(PlannedNotification(reminder: r, at: due, onDueDay: true));
    }
  }
  plan.sort((a, b) => a.at.compareTo(b.at));
  // Android keeps at most 500 alarms per app.
  return plan.take(400).toList();
}

/// Schedules reminder notifications on the device. No server involved.
class NotificationsService {
  NotificationsService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const hour = 9;

  /// The audience is in Saudi Arabia, so times follow Riyadh.
  static const timeZone = 'Asia/Riyadh';

  static const _channel = AndroidNotificationDetails(
    'reminders',
    'Reminders',
    channelDescription:
        'Car reminders: registration, inspection, '
        'insurance, maintenance and driving license.',
    importance: Importance.high,
    priority: Priority.high,
  );

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(timeZone));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Shows the system dialog on Android 13+ (once, until answered).
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await init();
    return await _android?.requestNotificationsPermission() ?? true;
  }

  Future<bool> areEnabled() async {
    if (kIsWeb) return false;
    await init();
    return await _android?.areNotificationsEnabled() ?? true;
  }

  /// On sign-out and account deletion: nothing stays scheduled.
  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await init();
    await _plugin.cancelAll();
  }

  /// Replaces every scheduled notification with the plan for [reminders].
  Future<void> reschedule(List<Reminder> reminders, Locale locale) async {
    // The web demo has no local notifications plugin.
    if (kIsWeb) return;
    await init();
    await _plugin.cancelAll();
    final l10n = lookupAppLocalizations(locale);
    final now = tz.TZDateTime.now(tz.local);
    final plan = planNotifications(
      reminders,
      DateTime(now.year, now.month, now.day, now.hour, now.minute),
    );
    for (var i = 0; i < plan.length; i++) {
      final p = plan[i];
      try {
        await _plugin.zonedSchedule(
          id: i,
          scheduledDate: tz.TZDateTime(
            tz.local,
            p.at.year,
            p.at.month,
            p.at.day,
            p.at.hour,
          ),
          notificationDetails: const NotificationDetails(android: _channel),
          // Inexact: no "exact alarms" permission needed; may arrive a few
          // minutes late.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: notificationTitle(l10n, p.reminder),
          body: notificationBody(l10n, p.reminder, p.onDueDay),
        );
      } catch (e) {
        debugPrint('Could not schedule a reminder: ${e.runtimeType}');
      }
    }
  }
}
