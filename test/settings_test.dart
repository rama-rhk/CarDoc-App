import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/l10n/locale_provider.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/features/auth/auth_providers.dart';
import 'package:cardoc/features/auth/auth_repository.dart';
import 'package:cardoc/features/cars/car.dart';
import 'package:cardoc/features/cars/car_review_screen.dart';
import 'package:cardoc/features/cars/cars_providers.dart';
import 'package:cardoc/features/cars/cars_repository.dart';
import 'package:cardoc/features/reminders/reminders_providers.dart';
import 'package:cardoc/features/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const kia = Car(
  id: 'c1',
  make: 'كيا',
  model: 'K5',
  year: 2019,
  odometerKm: 142000,
  relationship: CarRelationship.owner,
  color: CarColor.white,
  bodyType: BodyType.sedanMid,
);
const tucson = Car(
  id: 'c2',
  make: 'هيونداي',
  model: 'توسان',
  relationship: CarRelationship.family,
);

class FakeAuth implements AuthRepository {
  String? language;
  @override
  String? get email => 'test@example.com';
  @override
  Future<String?> fetchFullName() async => 'سارة';
  @override
  Future<void> updateLanguage(String code) async => language = code;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeCars implements CarsRepository {
  String active = 'c1';
  NewCar? updated;
  @override
  Future<List<Car>> fetchCars() async => [kia, tucson];
  @override
  Future<Car?> fetchActiveCar() async => active == 'c1' ? kia : tucson;
  @override
  Future<void> setActiveCar(String carId) async => active = carId;
  @override
  Future<void> updateCar(String carId, NewCar car) async => updated = car;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeSync extends ReminderSync {
  FakeSync(super.ref);
  @override
  Future<void> sync() async {}
}

Widget app(Widget home, FakeAuth auth, FakeCars cars) => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(auth),
    carsRepositoryProvider.overrideWithValue(cars),
    reminderSyncProvider.overrideWith(FakeSync.new),
  ],
  child: Consumer(
    builder: (context, ref, _) {
      final locale = ref.watch(localeProvider);
      return MaterialApp(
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
      );
    },
  ),
);

void main() {
  testWidgets('account, cars with the current one, and switching (FR-12)', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1080, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final cars = FakeCars();
    await tester.pumpWidget(app(const SettingsScreen(), FakeAuth(), cars));
    await tester.pumpAndSettle();

    expect(find.text('سارة'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('كيا K5'), findsOneWidget);
    expect(find.text('هيونداي توسان'), findsOneWidget);
    expect(find.text('السيارة الحالية'), findsOneWidget);

    await tester.tap(find.text('هيونداي توسان'));
    await tester.pumpAndSettle();
    expect(cars.active, 'c2');
  });

  testWidgets('language switch changes direction and is saved (FR-04)', (
    tester,
  ) async {
    final auth = FakeAuth();
    await tester.pumpWidget(app(const SettingsScreen(), auth, FakeCars()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(auth.language, 'en');
    expect(find.text('Settings'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Settings'))),
      TextDirection.ltr,
    );
  });

  testWidgets('account deletion needs the confirmation word (FR-05)', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                builder: (_) => const DeleteAccountDialog(),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        FakeAuth(),
        FakeCars(),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final confirm = find.widgetWithText(FilledButton, 'حذف نهائي');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'حذف');
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
  });

  testWidgets('edit car: the form is prefilled and saves changes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1080, 12000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final cars = FakeCars();
    await tester.pumpWidget(
      app(const CarReviewScreen(car: kia), FakeAuth(), cars),
    );
    await tester.pumpAndSettle();

    expect(find.text('تعديل السيارة'), findsOneWidget);
    expect(find.text('142000'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'K5'), 'سبورتاج');
    await tester.tap(find.text('حفظ التعديلات'));
    await tester.pumpAndSettle();

    expect(cars.updated?.model, 'سبورتاج');
    expect(cars.updated?.relationship, CarRelationship.owner);
    expect(cars.updated?.odometerKm, 142000);
  });
}
