import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/features/cars/car.dart';
import 'package:cardoc/features/cars/cars_providers.dart';
import 'package:cardoc/features/maintenance/maintenance_form.dart';
import 'package:cardoc/features/maintenance/maintenance_providers.dart';
import 'package:cardoc/features/maintenance/maintenance_record.dart';
import 'package:cardoc/features/maintenance/maintenance_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

const car = Car(
  id: 'car-1',
  make: 'كيا',
  model: 'K5',
  relationship: CarRelationship.owner,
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

Widget screen(List<MaintenanceRecord> records) => wrap(
  const MaintenanceScreen(),
  overrides: [
    activeCarProvider.overrideWith((ref) async => car),
    maintenanceRecordsProvider.overrideWith((ref, id) async => records),
  ],
);

void main() {
  group('MaintenanceRecord', () {
    test('reads a row; unknown type becomes other; blank notes are null', () {
      final r = MaintenanceRecord.fromJson({
        'id': 'x',
        'car_id': 'car-1',
        'type': 'oil_change',
        'service_date': '2026-11-02',
        'odometer_km': 140000,
        'notes': '  ',
      })!;
      expect(r.type, MaintenanceType.oilChange);
      expect(r.serviceDate, DateTime(2026, 11, 2));
      expect(r.notes, isNull);
      expect(MaintenanceType.fromDb('something'), MaintenanceType.other);
      expect(MaintenanceRecord.fromJson({'car_id': 'c'}), isNull);
    });

    test('newest first (FR-15)', () {
      MaintenanceRecord at(int day) => MaintenanceRecord(
        carId: 'c',
        type: MaintenanceType.tires,
        serviceDate: DateTime(2026, 1, day),
      );
      expect(
        MaintenanceRecord.newestFirst([
          at(3),
          at(20),
          at(9),
        ]).map((r) => r.serviceDate.day),
        [20, 9, 3],
      );
    });
  });

  group('MaintenanceScreen (screen 7)', () {
    testWidgets('empty log shows the empty state and the add button', (
      tester,
    ) async {
      await tester.pumpWidget(screen(const []));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد سجلات صيانة بعد'), findsOneWidget);
      expect(find.text('إضافة سجل'), findsOneWidget);
    });

    testWidgets('records listed newest first with mileage and notes', (
      tester,
    ) async {
      await tester.pumpWidget(
        screen([
          MaintenanceRecord(
            id: 'a',
            carId: 'car-1',
            type: MaintenanceType.tires,
            serviceDate: DateTime(2025, 3, 1),
          ),
          MaintenanceRecord(
            id: 'b',
            carId: 'car-1',
            type: MaintenanceType.oilChange,
            serviceDate: DateTime(2026, 11, 2),
            odometerKm: 140000,
            notes: 'زيت 5W-30',
          ),
        ]),
      );
      await tester.pumpAndSettle();
      final oil = tester.getTopLeft(find.text('تغيير الزيت')).dy;
      final tires = tester.getTopLeft(find.text('الإطارات')).dy;
      expect(oil, lessThan(tires));
      expect(find.textContaining('كم'), findsOneWidget);
      expect(find.text('زيت 5W-30'), findsOneWidget);
    });
  });

  testWidgets('form: save needs a type; returns the entered values', (
    tester,
  ) async {
    MaintenanceRecord? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  result = await showMaintenanceForm(context, carId: 'car-1'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final save = find.widgetWithText(FilledButton, 'حفظ');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tester.tap(find.text('البطارية'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).first, '١٤٢٥٠٠');
    await tester.enterText(find.byType(TextField).last, ' بطارية جديدة ');
    await tester.pump();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(result?.type, MaintenanceType.battery);
    expect(result?.odometerKm, 142500);
    expect(result?.notes, 'بطارية جديدة');
    expect(result?.carId, 'car-1');
  });
}
