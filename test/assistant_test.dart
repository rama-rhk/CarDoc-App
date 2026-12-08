import 'package:cardoc/core/l10n/app_localizations.dart';
import 'package:cardoc/core/theme/app_theme.dart';
import 'package:cardoc/features/assistant/assistant_providers.dart';
import 'package:cardoc/features/assistant/assistant_reply.dart';
import 'package:cardoc/features/assistant/assistant_repository.dart';
import 'package:cardoc/features/assistant/assistant_screen.dart';
import 'package:cardoc/features/cars/car.dart';
import 'package:cardoc/features/cars/cars_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAssistant implements AssistantRepository {
  FakeAssistant(this.answers);

  /// Each call takes the next answer: an AssistantReply or an AssistantError.
  final List<Object> answers;
  final calls = <({String message, List<ChatTurn> history})>[];

  @override
  Future<AssistantReply> send({
    required String carId,
    required String message,
    required List<ChatTurn> history,
  }) async {
    calls.add((message: message, history: List.of(history)));
    final next = answers.removeAt(0);
    if (next is AssistantError) throw next;
    return next as AssistantReply;
  }
}

const car = Car(
  id: 'car-1',
  make: 'كيا',
  model: 'K5',
  year: 2021,
  odometerKm: 142000,
  relationship: CarRelationship.owner,
);

const urgent = AssistantReply(
  reply: 'المحرك أسخن من الطبيعي.',
  possibleCauses: ['نقص سائل التبريد'],
  severity: Severity.emergency,
  nextStep: 'التوقف في مكان آمن.',
  needsWorkshop: true,
  safeToDrive: SafeToDrive.no,
);

const plain = AssistantReply(
  reply: 'آخر تغيير زيت كان قبل 40 يوماً.',
  severity: Severity.low,
  safeToDrive: SafeToDrive.yes,
);

Widget app(FakeAssistant assistant, {Car? activeCar = car, List<Uri>? opened}) {
  const locale = Locale('ar');
  return ProviderScope(
    overrides: [
      activeCarProvider.overrideWith((ref) async => activeCar),
      assistantRepositoryProvider.overrideWithValue(assistant),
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
      home: AssistantScreen(
        open: (uri) async {
          opened?.add(uri);
          return true;
        },
      ),
    ),
  );
}

void main() {
  test('reply from JSON: safe defaults and at most 3 causes', () {
    final r = AssistantReply.fromJson({
      'reply': ' نص ',
      'possible_causes': ['a', '', 'b', 'c', 'd'],
      'severity': 'unknown',
      'needs_workshop': 'yes',
    })!;
    expect(r.reply, 'نص');
    expect(r.possibleCauses, ['a', 'b', 'c']);
    expect(r.severity, Severity.medium);
    expect(r.safeToDrive, SafeToDrive.caution);
    expect(r.needsWorkshop, isFalse);
    expect(AssistantReply.fromJson({'reply': ''}), isNull);
    expect(urgent.isUrgent, isTrue);
    expect(plain.isUrgent, isFalse);
  });

  test('history keeps the last 10 turns as role and text', () {
    final turns = <ChatTurn>[
      for (var i = 0; i < 6; i++) ...[
        UserTurn('q$i'),
        const AssistantTurn(plain),
      ],
    ];
    final json = AssistantRepository.historyJson(turns);
    expect(json, hasLength(10));
    expect(json.first, {'role': 'user', 'content': 'q1'});
    expect(json.last['role'], 'assistant');
  });

  testWidgets('suggestion sends; urgent reply shows emergency and workshops', (
    tester,
  ) async {
    final assistant = FakeAssistant([urgent]);
    final opened = <Uri>[];
    await tester.pumpWidget(app(assistant, opened: opened));
    await tester.pumpAndSettle();

    expect(find.text('يعرف سيارتك: كيا K5 2021 · 142,000 كم'), findsOneWidget);
    await tester.tap(find.text('مؤشر الحرارة ارتفع، وش أسوي؟'));
    await tester.pumpAndSettle();

    expect(assistant.calls.single.message, 'مؤشر الحرارة ارتفع، وش أسوي؟');
    expect(assistant.calls.single.history, isEmpty);
    expect(find.text('فتح صفحة الطوارئ'), findsOneWidget);
    expect(find.text('الخطورة: طارئة'), findsOneWidget);
    expect(find.text('القيادة الآن: غير آمنة'), findsOneWidget);
    expect(find.text('تشخيص مبدئي، والفحص الأكيد في الورشة.'), findsOneWidget);

    // The workshops card opens a Google Maps search; no location is read.
    await tester.scrollUntilVisible(
      find.text('عرض الورش في الخرائط'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('عرض الورش في الخرائط'));
    await tester.pump();
    expect(opened.single.host, 'www.google.com');
    expect(opened.single.queryParameters['query'], 'ورشة سيارات');
  });

  testWidgets('typed message carries the history; new chat clears it', (
    tester,
  ) async {
    final assistant = FakeAssistant([plain, plain]);
    await tester.pumpWidget(app(assistant));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'متى أغير الزيت؟');
    await tester.pump();
    await tester.tap(find.byTooltip('إرسال'));
    await tester.pumpAndSettle();
    // A plain answer has no diagnosis rows.
    expect(find.text('آخر تغيير زيت كان قبل 40 يوماً.'), findsOneWidget);
    expect(find.textContaining('الخطورة'), findsNothing);

    await tester.enterText(find.byType(TextField), 'وبعدها؟');
    await tester.pump();
    await tester.tap(find.byTooltip('إرسال'));
    await tester.pumpAndSettle();
    expect(assistant.calls.last.history, hasLength(2));

    await tester.tap(find.byTooltip('محادثة جديدة'));
    await tester.pumpAndSettle();
    expect(find.text('آخر تغيير زيت كان قبل 40 يوماً.'), findsNothing);
    expect(find.text('أسئلة شائعة'), findsOneWidget);
  });

  testWidgets('no internet: message, emergency link, retry resends', (
    tester,
  ) async {
    final assistant = FakeAssistant([
      const AssistantError(AssistantFailure.noInternet),
      plain,
    ]);
    await tester.pumpWidget(app(assistant));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'سؤال');
    await tester.pump();
    await tester.tap(find.byTooltip('إرسال'));
    await tester.pumpAndSettle();
    expect(find.textContaining('لا يوجد اتصال بالإنترنت'), findsOneWidget);
    expect(find.text('فتح صفحة الطوارئ'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    expect(assistant.calls, hasLength(2));
    expect(assistant.calls.last.message, 'سؤال');
    expect(assistant.calls.last.history, isEmpty);
    expect(find.text('سؤال'), findsOneWidget);
    expect(find.text('آخر تغيير زيت كان قبل 40 يوماً.'), findsOneWidget);
  });

  testWidgets('daily limit: message without retry', (tester) async {
    final assistant = FakeAssistant([
      const AssistantError(AssistantFailure.dailyLimit),
    ]);
    await tester.pumpWidget(app(assistant));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'سؤال');
    await tester.pump();
    await tester.tap(find.byTooltip('إرسال'));
    await tester.pumpAndSettle();
    expect(find.textContaining('انتهت رسائل اليوم'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsNothing);
  });

  testWidgets('no car: asks to add one', (tester) async {
    await tester.pumpWidget(app(FakeAssistant([]), activeCar: null));
    await tester.pumpAndSettle();
    expect(
      find.text('إضافة السيارة أولاً تساعد المساعد على فهم حالتها.'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsNothing);
  });
}
