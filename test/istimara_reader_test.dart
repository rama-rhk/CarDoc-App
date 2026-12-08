import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/features/auth/auth_providers.dart';
import 'package:cardoc/features/cars/car.dart';
import 'package:cardoc/features/cars/car_review_screen.dart';
import 'package:cardoc/features/cars/istimara_reader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> f(Object? value, [String confidence = 'high']) => {
  'value': value,
  'confidence': confidence,
};

final ok = {
  'status': 'ok',
  'document_type': 'istimara',
  'fields': {
    'owner_name': f('عبير محمد الشاوي'),
    'owner_name_latin': f('Abeer Mohammed Alshawi'),
    'plate_number': f('أ ب ج 1234'),
    'make': f('Toyota'),
    'model': f('Camry', 'low'),
    'year': f(2019),
    'registration_expiry': f('2027-03-14'),
    'color': f('white'),
    'body_type': f('sedan_mid'),
  },
};

void main() {
  group('draftFromReadResult', () {
    test('fills every field and marks low confidence', () {
      final d = draftFromReadResult(ok);
      expect(d.make, 'Toyota');
      expect(d.model, 'Camry');
      expect(d.year, 2019);
      expect(d.plateNumber, 'أ ب ج 1234');
      expect(d.ownerName, 'عبير محمد الشاوي');
      expect(d.ownerNameLatin, 'Abeer Mohammed Alshawi');
      expect(d.registrationExpiry, DateTime(2027, 3, 14));
      expect(d.color, CarColor.white);
      expect(d.bodyType, BodyType.sedanMid);
      expect(d.lowConfidence, {'model'});
    });

    test('missing values become null and are highlighted', () {
      final fields = Map.of(ok['fields']! as Map<String, Object?>)
        ..['plate_number'] = f(null, 'low')
        ..['year'] = f(1975)
        ..['color'] = f('purple');
      final d = draftFromReadResult({...ok, 'fields': fields});
      expect(d.plateNumber, isNull);
      expect(d.year, isNull);
      expect(d.color, isNull);
      expect(d.lowConfidence, containsAll(['plate', 'model']));
    });

    ReadFailure failureOf(Object? data) {
      try {
        draftFromReadResult(data);
      } on ReadError catch (e) {
        return e.failure;
      }
      fail('expected a ReadError');
    }

    test('status and broken answers map to failures', () {
      expect(failureOf({'status': 'unclear'}), ReadFailure.unclear);
      expect(
        failureOf({'status': 'wrong_document'}),
        ReadFailure.wrongDocument,
      );
      expect(failureOf('not json'), ReadFailure.generic);
      expect(failureOf({'status': 'ok', 'fields': {}}), ReadFailure.unclear);
    });
  });

  Widget app(String userName, CarDraft draft) {
    const locale = Locale('ar');
    return ProviderScope(
      overrides: [fullNameProvider.overrideWith((ref) async => userName)],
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
        home: CarReviewScreen(draft: draft),
      ),
    );
  }

  testWidgets(
    'English account name matches the Arabic owner via Latin spelling',
    (tester) async {
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      // Tall enough that the whole form, shape cards included, is built.
      tester.view.physicalSize = const Size(1080, 12000);
      await tester.pumpWidget(app('Abeer Alshawi', draftFromReadResult(ok)));
      await tester.pumpAndSettle();
      expect(find.text('حفظ السيارة'), findsOneWidget);
      expect(find.text('ما علاقتك بهذه السيارة؟'), findsNothing);
      // Low-confidence model field is highlighted.
      expect(find.text('يُرجى التأكد من هذه القيمة'), findsOneWidget);

      // Editing the owner name drops the Latin spelling, so the question returns.
      final owner = find.byType(EditableText).at(4);
      await tester.enterText(owner, 'محمد سعد الدوسري');
      await tester.pumpAndSettle();
      expect(find.text('ما علاقتك بهذه السيارة؟'), findsOneWidget);
    },
  );
}
