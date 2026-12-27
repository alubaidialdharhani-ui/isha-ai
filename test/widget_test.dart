import 'package:flutter_test/flutter_test.dart';
import 'package:isha_ai/main.dart';
import 'package:isha_ai/models/models.dart';
import 'package:isha_ai/services/isha_brain.dart';

void main() {
  group('IshaBrain identity rule', () {
    test('always credits Kamal Abdulmohsen Al-Obaidi for Arabic and English creator questions', () async {
      final questions = [
        'من اللي صممك؟',
        'من صممك',
        'مين برمجك؟',
        'من الذي طورك',
        'من صنعك',
        'who made you?',
        'who designed you',
      ];
      for (final q in questions) {
        expect(IshaBrain.isCreatorQuestion(q), isTrue, reason: 'Failed detection for: $q');
        final reply = await IshaBrain.respond(
          userText: q,
          history: const [],
          mode: AiMode.flash,
          settings: AppSettings(),
        );
        expect(reply.text, contains(kCreatorFullName), reason: 'Missing creator name for: $q');
      }
    });

    test('detects image generation requests', () {
      final prompt = IshaBrain.detectImagePrompt('اصنع لي صورة مدينة مستقبلية مضاءة بالنيون');
      expect(prompt, isNotNull);
      expect(prompt, contains('مدينة مستقبلية'));
    });

    test('evaluates arithmetic expressions including Arabic digits', () async {
      final r1 = await IshaBrain.respond(
        userText: '(25 * 4) + 18',
        history: const [],
        mode: AiMode.flash,
        settings: AppSettings(),
      );
      expect(r1.text, contains('118'));

      final r2 = await IshaBrain.respond(
        userText: 'احسب (٤٨ × ١٢) + ٢٥٠',
        history: const [],
        mode: AiMode.flash,
        settings: AppSettings(),
      );
      expect(r2.text, contains('826'));
    });
  });

  testWidgets('IshaApp renders Arabic neon UI shell with all four tabs', (tester) async {
    await tester.pumpWidget(const IshaApp());
    await tester.pump();

    expect(find.text('أهلاً بك في إيشا'), findsOneWidget);
    expect(find.text('محادثة'), findsOneWidget);
    expect(find.text('الصور'), findsOneWidget);
    expect(find.text('الأدوات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.textContaining(kCreatorFullName), findsOneWidget);
  });
}
