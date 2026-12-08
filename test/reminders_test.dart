import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/features/cars/car.dart';
import 'package:cardoc/features/cars/cars_providers.dart';
import 'package:cardoc/features/maintenance/maintenance_providers.dart';
import 'package:cardoc/features/maintenance/maintenance_record.dart';
import 'package:cardoc/features/maintenance/maintenance_repository.dart';
import 'package:cardoc/features/reminders/reminders_repository.dart';
import 'package:cardoc/features/reminders/notifications_service.dart';
import 'package:cardoc/features/reminders/reminder_editor.dart';
import 'package:cardoc/features/reminders/reminder_summary.dart';
import 'package:cardoc/features/reminders/reminders_providers.dart';
import 'package:cardoc/features/reminders/reminders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

final today = DateTime.now();

class FakeMaintenanceRepo implements MaintenanceRepository {
  final saved = <MaintenanceRecord>[];
  @override
  Future<void> save(MaintenanceRecord r) async => saved.add(r);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeRemindersRepo implements RemindersRepository {
  final done = <String>[];
  @override
  Future<void> markDone(String id) async => done.add(id);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeSync extends ReminderSync {
  FakeSync(super.ref);
  @override
  Future<void> changed() async {}
}

DateTime inDays(int d) => DateTime(today.year, today.month, today.day + d);

Car car({CarRelationship relationship = CarRelationship.owner}) => Car(
  id: 'car-1',
  make: 'كيا',
  model: 'K5',
  odometerKm: 142000,
  relationship: relationship,
);

Widget wrap(Widget home, {List<Override> overrides = const []}) {
  const locale = Locale('ar');
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: AppTheme.light(locale),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

Widget screen({
  required List<Reminder> reminders,
  CarRelationship relationship = CarRelationship.owner,
  bool notificationsOn = true,
  List<Uri>? opened,
  List<Override> extra = const [],
}) => wrap(
  RemindersScreen(
    open: (uri) async {
      opened?.add(uri);
      return true;
    },
  ),
  overrides: [
    activeCarProvider.overrideWith(
      (ref) async => car(relationship: relationship),
    ),
    carRemindersProvider.overrideWith((ref, id) async => reminders),
    notificationsEnabledProvider.overrideWith((ref) async => notificationsOn),
    ...extra,
  ],
);

void main() {
  group('planNotifications (FR-19)', () {
    final now = DateTime(2026, 12, 8, 12);

    test('one before (at 9:00) and one on the due day', () {
      final r = Reminder(
        type: ReminderType.insurance,
        dueDate: DateTime(2026, 12, 30),
        notifyDaysBefore: 7,
      );
      final plan = planNotifications([r], now);
      expect(plan.map((p) => p.at), [
        DateTime(2026, 12, 23, 9),
        DateTime(2026, 12, 30, 9),
      ]);
      expect(plan.map((p) => p.onDueDay), [false, true]);
    });

    test('past times are skipped, results sorted by time', () {
      final soon = Reminder(
        type: ReminderType.registration,
        dueDate: DateTime(2026, 12, 10),
        notifyDaysBefore: 7,
      ); // "before" already passed
      final today9 = Reminder(
        type: ReminderType.inspection,
        dueDate: DateTime(2026, 12, 8),
      ); // 9:00 already passed
      final later = Reminder(
        type: ReminderType.maintenance,
        dueDate: DateTime(2026, 12, 9),
        notifyDaysBefore: 1,
      ); // before = today 9:00, passed
      final plan = planNotifications([soon, today9, later], now);
      expect(plan.map((p) => p.at), [
        DateTime(2026, 12, 9, 9),
        DateTime(2026, 12, 10, 9),
      ]);
      expect(plan.every((p) => p.onDueDay), isTrue);
    });
  });

  group('RemindersScreen (screen 8)', () {
    testWidgets('groups by status and lists the missing types', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1080, 4000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        screen(
          reminders: [
            Reminder(
              id: 'a',
              carId: 'car-1',
              type: ReminderType.registration,
              dueDate: inDays(-3),
            ),
            Reminder(
              id: 'b',
              carId: 'car-1',
              type: ReminderType.inspection,
              dueDate: inDays(10),
            ),
            Reminder(
              id: 'c',
              carId: 'car-1',
              type: ReminderType.insurance,
              dueDate: inDays(90),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('متأخرة'), findsOneWidget);
      expect(find.text('قريبة (خلال 30 يوماً)'), findsOneWidget);
      expect(find.text('لاحقاً'), findsOneWidget);
      expect(find.text('لم تُسجَّل بعد'), findsOneWidget);
      // Maintenance and the license are not recorded yet.
      expect(find.text('إضافة تاريخ'), findsNWidgets(2));
      expect(find.text('التنبيه قبل أسبوع'), findsNWidgets(3));
      // Official buttons only for registration and inspection here.
      expect(find.text('فتح أبشر'), findsOneWidget);
      expect(find.text('حجز موعد الفحص'), findsOneWidget);
      // Owner: no FR-21 note. Notifications on: no warning.
      expect(find.textContaining('حساب مالك السيارة'), findsNothing);
      expect(find.text('السماح بالإشعارات'), findsNothing);
    });

    testWidgets('official button opens Absher (FR-20)', (tester) async {
      final opened = <Uri>[];
      await tester.pumpWidget(
        screen(
          opened: opened,
          reminders: [
            Reminder(
              id: 'a',
              carId: 'car-1',
              type: ReminderType.registration,
              dueDate: inDays(5),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('فتح أبشر'));
      await tester.pump();
      expect(opened, [OfficialLinks.absher]);
    });

    testWidgets('not the owner: registration note (FR-21)', (tester) async {
      await tester.pumpWidget(
        screen(
          relationship: CarRelationship.family,
          reminders: [
            Reminder(
              id: 'a',
              carId: 'car-1',
              type: ReminderType.registration,
              dueDate: inDays(5),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('حساب مالك السيارة'), findsOneWidget);
    });

    testWidgets('notifications off shows the allow button', (tester) async {
      await tester.pumpWidget(
        screen(reminders: const [], notificationsOn: false),
      );
      await tester.pumpAndSettle();
      expect(find.text('السماح بالإشعارات'), findsOneWidget);
      expect(find.text('إضافة تاريخ'), findsNWidgets(5));
    });
  });

  group('ReminderEditor', () {
    testWidgets('save is off until a date is picked; returns notify choice', (
      tester,
    ) async {
      Reminder? result;
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => result = await showReminderEditor(
                  context,
                  Reminder(
                    carId: 'car-1',
                    type: ReminderType.insurance,
                    dueDate: today,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('إضافة موعد التأمين'), findsOneWidget);
      final save = find.widgetWithText(FilledButton, 'حفظ');
      expect(tester.widget<FilledButton>(save).onPressed, isNull);

      await tester.tap(find.text('اختيار التاريخ'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('حسنًا').evaluate().isNotEmpty
            ? find.text('حسنًا')
            : find.text('OK'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('قبل أسبوعين'));
      await tester.pump();
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(result?.notifyDaysBefore, 14);
      expect(result?.type, ReminderType.insurance);
    });
  });

  group('done maintenance reminder becomes a record (8 Dec)', () {
    Future<(FakeMaintenanceRepo, FakeRemindersRepo)> openDone(
      WidgetTester tester,
    ) async {
      final maintenance = FakeMaintenanceRepo();
      final reminders = FakeRemindersRepo();
      await tester.binding.setSurfaceSize(const Size(1080, 3000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        screen(
          reminders: [
            Reminder(
              id: 'm',
              carId: 'car-1',
              type: ReminderType.maintenance,
              dueDate: inDays(2),
            ),
          ],
          extra: [
            maintenanceRepositoryProvider.overrideWithValue(maintenance),
            remindersRepositoryProvider.overrideWithValue(reminders),
            reminderSyncProvider.overrideWith(FakeSync.new),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تحديد كمُنجَز'));
      await tester.pumpAndSettle();
      return (maintenance, reminders);
    }

    testWidgets('form opens prefilled; cancel changes nothing', (tester) async {
      final (maintenance, reminders) = await openDone(tester);
      expect(find.text('تسجيل الصيانة المنجزة'), findsOneWidget);
      expect(find.text('142000'), findsOneWidget);
      await tester.tapAt(const Offset(20, 20)); // outside the sheet
      await tester.pumpAndSettle();
      expect(maintenance.saved, isEmpty);
      expect(reminders.done, isEmpty);
    });

    testWidgets('save adds the record, closes the reminder, asks next date', (
      tester,
    ) async {
      final (maintenance, reminders) = await openDone(tester);
      await tester.tap(find.text('تغيير الزيت'));
      await tester.pump();
      final save = find.widgetWithText(FilledButton, 'حفظ');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(maintenance.saved.single.type, MaintenanceType.oilChange);
      expect(maintenance.saved.single.odometerKm, 142000);
      expect(maintenance.saved.single.carId, 'car-1');
      expect(reminders.done, ['m']);
      expect(find.text('موعد الصيانة القادمة؟'), findsOneWidget);
    });
  });
}
