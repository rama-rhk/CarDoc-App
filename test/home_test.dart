import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/features/auth/auth_providers.dart';
import 'package:cardoc/features/cars/car.dart';
import 'package:cardoc/features/cars/cars_providers.dart';
import 'package:cardoc/features/home/home_screen.dart';
import 'package:cardoc/features/reminders/reminder_summary.dart';
import 'package:cardoc/features/reminders/reminders_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final today = DateTime.now();
DateTime inDays(int d) => DateTime(today.year, today.month, today.day + d);

const car = Car(
  id: 'car-1',
  make: 'تويوتا',
  model: 'كامري',
  year: 2019,
  plateNumber: 'أ ب ج 1234',
  odometerKm: 142000,
  relationship: CarRelationship.owner,
  color: CarColor.white,
  bodyType: BodyType.sedanMid,
);

Widget app({Car? activeCar = car, List<Reminder> reminders = const []}) {
  const locale = Locale('ar');
  return ProviderScope(
    overrides: [
      fullNameProvider.overrideWith((ref) async => 'سارة'),
      activeCarProvider.overrideWith((ref) async => activeCar),
      carRemindersProvider.overrideWith((ref, id) async => reminders),
    ],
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
      home: const HomeScreen(),
    ),
  );
}

void main() {
  group('ReminderSummary', () {
    test('no reminders, or only later ones, means all on time', () {
      expect(ReminderSummary.of([], today).top, isNull);
      final later = Reminder(type: ReminderType.insurance, dueDate: inDays(31));
      expect(ReminderSummary.of([later], today).top, isNull);
    });

    test(
      'most overdue first, then nearest; +N counts the other urgent ones',
      () {
        final soon = Reminder(
          type: ReminderType.maintenance,
          dueDate: inDays(5),
        );
        final late1 = Reminder(
          type: ReminderType.registration,
          dueDate: inDays(-2),
        );
        final late9 = Reminder(
          type: ReminderType.inspection,
          dueDate: inDays(-9),
        );
        final later = Reminder(
          type: ReminderType.insurance,
          dueDate: inDays(90),
        );
        final s = ReminderSummary.of([soon, late1, later, late9], today);
        expect(s.top, late9);
        expect(s.more, 2);

        final onlySoon = ReminderSummary.of([later, soon], today);
        expect(onlySoon.top, soon);
        expect(onlySoon.more, 0);
      },
    );

    test('status boundaries: today is soon, day 30 is soon, day 31 later', () {
      Reminder r(int d) =>
          Reminder(type: ReminderType.maintenance, dueDate: inDays(d));
      expect(r(-1).status(today), ReminderStatus.overdue);
      expect(r(0).status(today), ReminderStatus.soon);
      expect(r(30).status(today), ReminderStatus.soon);
      expect(r(31).status(today), ReminderStatus.later);
    });
  });

  testWidgets('home shows greeting, car card and all-on-time', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('هلا سارة'), findsOneWidget);
    expect(find.text('كيف سيارتك اليوم؟'), findsOneWidget);
    expect(find.text('تويوتا'), findsOneWidget);
    expect(find.text('كامري'), findsOneWidget);
    expect(find.textContaining('2019'), findsOneWidget);
    expect(find.textContaining('142,000'), findsOneWidget);
    expect(find.text('كلها بوقتها ✓'), findsOneWidget);
    expect(find.text('المساعد الذكي'), findsOneWidget);
    expect(find.text('طوارئ'), findsOneWidget);
    expect(find.text('إضافة سيارة أخرى'), findsOneWidget);
  });

  testWidgets('reminder slot shows the most urgent one with +N', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      app(
        reminders: [
          Reminder(type: ReminderType.maintenance, dueDate: inDays(5)),
          Reminder(type: ReminderType.registration, dueDate: inDays(-3)),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الاستمارة · متأخر 3 أيام'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
  });

  testWidgets('no car shows the add-car prompt', (tester) async {
    await tester.pumpWidget(app(activeCar: null));
    await tester.pumpAndSettle();
    expect(find.text('لنبدأ بإضافة السيارة'), findsOneWidget);
    expect(find.text('إضافة سيارة'), findsOneWidget);
  });

  testWidgets('odometer dialog accepts Arabic digits and returns km', (
    tester,
  ) async {
    int? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showDialog<int>(
              context: context,
              builder: (_) => const OdometerDialog(current: 142000),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '١٥٠٠٠٠');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(result, 150000);
  });
}
