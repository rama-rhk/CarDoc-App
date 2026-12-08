import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/core/utils/open_url.dart';
import 'package:cardoc/features/emergency/emergency_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(UrlOpener open, {Locale locale = const Locale('ar')}) => MaterialApp(
  theme: AppTheme.light(locale),
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: EmergencyScreen(open: open),
);

void main() {
  testWidgets('shows safety steps and the five numbers with their bodies', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app((_) async => true));
    await tester.pumpAndSettle();

    expect(find.text('السلامة أولاً'), findsOneWidget);
    expect(find.text('تشغيل إشارات الطوارئ'), findsOneWidget);
    for (final (n, body) in [
      ('997', 'هيئة الهلال الأحمر السعودي'),
      ('911', 'الرياض ومكة المكرمة والشرقية · العمليات الأمنية'),
      ('993', 'الإدارة العامة للمرور'),
      ('996', 'أمن الطرق'),
      ('199033', 'نجم لخدمات التأمين'),
    ]) {
      expect(find.text(n), findsOneWidget);
      expect(find.text(body), findsOneWidget);
    }
    expect(find.textContaining('بدون إنترنت'), findsNothing);
  });

  testWidgets('tapping a number opens the dialer with it', (tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final opened = <Uri>[];
    await tester.pumpWidget(
      app((uri) async {
        opened.add(uri);
        return true;
      }),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('997'));
    await tester.tap(find.text('199033'));
    expect(opened.map((u) => u.toString()), ['tel:997', 'tel:199033']);
  });

  testWidgets('Najm button tries the store, then the web, then najm.sa', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final tried = <Uri>[];
    await tester.pumpWidget(
      app((uri) async {
        tried.add(uri);
        return false; // Nothing can open: every fallback is tried.
      }),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('صار حادث؟ تطبيق نجم ↗'));
    await tester.pumpAndSettle();
    expect(tried, [NajmLinks.playMarket, NajmLinks.playWeb, NajmLinks.website]);
    expect(find.text('تعذّر الفتح على هذا الجهاز'), findsOneWidget);
  });

  testWidgets('English is left-to-right', (tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app((_) async => true, locale: const Locale('en')));
    await tester.pumpAndSettle();
    expect(find.text('Safety first'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Safety first'))),
      TextDirection.ltr,
    );
  });
}
