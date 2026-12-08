import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/features/workshops/workshops_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(UrlOpenerResult result, List<Uri> opened, {String lang = 'ar'}) {
  final locale = Locale(lang);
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
    home: WorkshopsScreen(
      open: (uri) async {
        opened.add(uri);
        return result == UrlOpenerResult.opened;
      },
    ),
  );
}

enum UrlOpenerResult { opened, failed }

/// A phone-sized screen (390 × 844), like the design references.
void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  test('Maps search links: no key, no coordinates, query in the language', () {
    final ar = WorkshopService.oil.mapsUrl('ar');
    expect(ar.scheme, 'https');
    expect(ar.host, 'www.google.com');
    expect(ar.path, '/maps/search/');
    expect(ar.queryParameters, {'api': '1', 'query': 'تغيير زيت سيارات'});
    expect(
      WorkshopService.general.mapsUrl('en').queryParameters['query'],
      'car repair',
    );
  });

  testWidgets('six service cards; a tap opens that search', (tester) async {
    final opened = <Uri>[];
    phone(tester);
    await tester.pumpWidget(app(UrlOpenerResult.opened, opened));
    await tester.pumpAndSettle();

    for (final label in [
      'ورشة عامة',
      'تغيير الزيت',
      'الإطارات',
      'البطارية',
      'المكيّف',
      'الفرامل',
    ]) {
      expect(
        find.bySemanticsLabel('فتح $label في خرائط Google'),
        findsOneWidget,
      );
    }
    expect(find.textContaining('CarDoc لا يرشّح'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('فتح الإطارات في خرائط Google'));
    await tester.pump();
    expect(opened.single, WorkshopService.tires.mapsUrl('ar'));
  });

  testWidgets('English cards search in English', (tester) async {
    final opened = <Uri>[];
    phone(tester);
    await tester.pumpWidget(app(UrlOpenerResult.opened, opened, lang: 'en'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Open Brakes in Google Maps'));
    await tester.pump();
    expect(opened.single.queryParameters['query'], 'brake repair');
  });

  testWidgets('no app to open the link: a message', (tester) async {
    final opened = <Uri>[];
    phone(tester);
    await tester.pumpWidget(app(UrlOpenerResult.failed, opened));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('فتح ورشة عامة في خرائط Google'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
