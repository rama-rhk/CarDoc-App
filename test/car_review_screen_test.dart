import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/features/auth/auth_providers.dart';
import 'package:cardoc/features/cars/car_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app() {
  const locale = Locale('ar');
  return ProviderScope(
    overrides: [fullNameProvider.overrideWith((ref) async => 'عبير الشاوي')],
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
      home: const CarReviewScreen(),
    ),
  );
}

Finder _field(String label) => find
    .descendant(
      of: find.byType(TextFormField),
      matching: find.byType(EditableText),
    )
    .at(
      // make, model, plate, odometer, owner (dropdown is not a TextFormField)
      const ['make', 'model', 'plate', 'odometer', 'owner'].indexOf(label),
    );

void main() {
  testWidgets('shape cards appear only after make, model and colour', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(
      find.text('يظهر شكل السيارة بعد كتابة الماركة والموديل واختيار اللون.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('سيدان متوسطة'), findsNothing);

    await tester.enterText(_field('make'), 'تويوتا');
    await tester.enterText(_field('model'), 'كامري');
    await tester.tap(find.bySemanticsLabel('أحمر'));
    await tester.pumpAndSettle();

    expect(find.text('اختيار الشكل الأقرب للسيارة'), findsOneWidget);
    // Seven image-only cards, names only for screen readers.
    for (final name in [
      'سيدان صغيرة',
      'سيدان متوسطة',
      'SUV متوسطة',
      'SUV كبيرة',
      'بيك أب',
      'هاتشباك',
      'فان',
    ]) {
      expect(find.bySemanticsLabel(name), findsOneWidget);
      expect(find.text(name), findsNothing);
    }
  });

  testWidgets('relationship question hides when owner name matches', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    // Owner name empty -> question shown.
    expect(find.text('ما علاقتك بهذه السيارة؟'), findsOneWidget);
    expect(find.text('السيارة باسمي'), findsOneWidget);

    await tester.enterText(_field('owner'), 'عبير محمد الشاوي');
    await tester.pumpAndSettle();
    expect(find.text('ما علاقتك بهذه السيارة؟'), findsNothing);

    await tester.enterText(_field('owner'), 'محمد سعد الدوسري');
    await tester.pumpAndSettle();
    expect(find.text('ما علاقتك بهذه السيارة؟'), findsOneWidget);
  });
}
