import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/features/auth/auth_messages.dart';
import 'package:cardoc/features/auth/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('ar')}) {
  return ProviderScope(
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
      home: child,
    ),
  );
}

void main() {
  testWidgets('Welcome screen shows Arabic texts in RTL', (tester) async {
    await tester.pumpWidget(_wrap(const WelcomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('الاسم'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(find.text('إرسال رمز التحقق'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.text('الاسم')));
    expect(dir, TextDirection.rtl);
  });

  testWidgets('Welcome screen validates empty name and bad email', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const WelcomeScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).last, 'not-an-email');
    await tester.ensureVisible(find.text('إرسال رمز التحقق'));
    await tester.tap(find.text('إرسال رمز التحقق'));
    await tester.pump();

    expect(find.text('الاسم مطلوب'), findsOneWidget);
    expect(find.text('صيغة البريد الإلكتروني غير صحيحة'), findsOneWidget);
  });

  testWidgets('Welcome screen switches to English in LTR', (tester) async {
    await tester.pumpWidget(
      _wrap(const WelcomeScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Send verification code'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.text('Name')));
    expect(dir, TextDirection.ltr);
  });

  test('Arabic-Indic digits become Latin digits', () {
    expect(toLatinDigits('٤٨٢٩١٥'), '482915');
    expect(toLatinDigits('۱۲۳'), '123');
    expect(toLatinDigits('12a'), '12a');
  });
}
