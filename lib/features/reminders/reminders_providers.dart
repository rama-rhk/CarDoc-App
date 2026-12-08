import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/l10n/locale_provider.dart';
import 'notifications_service.dart';
import 'reminder_summary.dart';
import 'reminders_repository.dart';

final remindersRepositoryProvider = Provider<RemindersRepository>(
  (ref) => RemindersRepository(Supabase.instance.client),
);

final notificationsServiceProvider = Provider<NotificationsService>(
  (ref) => NotificationsService(),
);

/// Open reminders of a car plus the driving license (home card, screen 8).
final carRemindersProvider = FutureProvider.autoDispose
    .family<List<Reminder>, String>(
      (ref, carId) => ref.watch(remindersRepositoryProvider).fetchForCar(carId),
    );

/// Whether a driving-license reminder already exists (FR-16: once per user).
final hasLicenseProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(remindersRepositoryProvider).hasLicense(),
);

/// Whether the device lets the app show notifications (screen 8 note).
final notificationsEnabledProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(notificationsServiceProvider).areEnabled(),
);

final reminderSyncProvider = Provider<ReminderSync>(ReminderSync.new);

/// Keeps the device's scheduled notifications equal to the saved reminders.
/// Called when the app opens and after every reminder change.
class ReminderSync {
  ReminderSync(this._ref);
  final Ref _ref;

  Future<void> sync() async {
    try {
      final reminders = await _ref
          .read(remindersRepositoryProvider)
          .fetchAllOpen();
      await _ref
          .read(notificationsServiceProvider)
          .reschedule(reminders, _ref.read(localeProvider));
    } catch (e) {
      // Offline or no permission: the next sync will try again.
      debugPrint('Reminder sync skipped: ${e.runtimeType}');
    }
  }

  /// After saving reminders: refresh the lists and the notifications.
  Future<void> changed() async {
    _ref.invalidate(carRemindersProvider);
    _ref.invalidate(hasLicenseProvider);
    await sync();
  }
}
