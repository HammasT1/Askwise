import 'package:askwise_ai/core/config/ai_config.dart';
import 'package:askwise_ai/core/utils/date_format.dart';
import 'package:askwise_ai/core/utils/debouncer.dart';
import 'package:askwise_ai/features/conversations/domain/title_generator.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TitleGenerator', () {
    test('uses a short first sentence', () {
      expect(
        TitleGenerator.fromMessage('how do streams work? also tell me more'),
        'How do streams work?',
      );
    });

    test('strips markdown, code and URLs', () {
      expect(
        TitleGenerator.fromMessage(
          '**Fix** this `bug` ```dart\nvoid main(){}\n``` at https://x.dev now',
        ),
        'Fix this bug at now',
      );
    });

    test('truncates on a word boundary with an ellipsis', () {
      final title = TitleGenerator.fromMessage(
        'please write a very detailed explanation of the observer pattern with examples in dart',
      );
      expect(title.length, lessThanOrEqualTo(49));
      expect(title, endsWith('…'));
      expect(title, startsWith('Please write'));
    });

    test('falls back when nothing is left', () {
      expect(
        TitleGenerator.fromMessage('```\ncode only\n```'),
        TitleGenerator.fallback,
      );
      expect(TitleGenerator.fromMessage('   '), TitleGenerator.fallback);
    });

    test('preview collapses whitespace and marks code', () {
      expect(TitleGenerator.preview('a\n\n**b**'), 'a b');
      expect(TitleGenerator.preview('see ```x```'), 'see [code]');
      expect(TitleGenerator.preview('x' * 200).length, 121);
    });
  });

  group('DateLabels', () {
    final now = DateTime(2026, 3, 14, 12);

    test('dayHeader', () {
      expect(DateLabels.dayHeader(now, now: now), 'Today');
      expect(
        DateLabels.dayHeader(DateTime(2026, 3, 13, 23), now: now),
        'Yesterday',
      );
      expect(DateLabels.dayHeader(DateTime(2026, 3, 10), now: now), 'Tuesday');
      expect(
        DateLabels.dayHeader(DateTime(2026, 1, 2), now: now),
        'Fri, Jan 2',
      );
      expect(
        DateLabels.dayHeader(DateTime(2024, 12, 8), now: now),
        'Dec 8, 2024',
      );
    });

    test('relative', () {
      expect(DateLabels.relative(now, now: now), 'now');
      expect(
        DateLabels.relative(now.subtract(const Duration(minutes: 5)), now: now),
        '5m',
      );
      expect(
        DateLabels.relative(now.subtract(const Duration(hours: 3)), now: now),
        '3h',
      );
      expect(DateLabels.relative(DateTime(2026, 3, 11), now: now), 'Wed');
      expect(DateLabels.relative(DateTime(2026, 1, 2), now: now), 'Jan 2');
      expect(
        DateLabels.relative(DateTime(2024, 1, 2), now: now),
        'Jan 2, 2024',
      );
    });

    test('time and isSameDay', () {
      // intl separates the period with a (narrow) no-break space.
      expect(
        DateLabels.time(DateTime(2026, 1, 1, 14, 5))
            .replaceAll(RegExp(r'\s'), ' '),
        '2:05 PM',
      );
      expect(
        DateLabels.isSameDay(DateTime(2026, 1, 1, 1), DateTime(2026, 1, 1, 23)),
        isTrue,
      );
    });
  });

  test('Debouncer runs only the last action', () {
    fakeAsync((async) {
      final calls = <int>[];
      final d = Debouncer(const Duration(milliseconds: 100));
      d(() => calls.add(1));
      async.elapse(const Duration(milliseconds: 50));
      d(() => calls.add(2));
      async.elapse(const Duration(milliseconds: 150));
      expect(calls, [2]);
      d(() => calls.add(3));
      d.dispose();
      async.elapse(const Duration(milliseconds: 200));
      expect(calls, [2]);
    });
  });

  group('AiConfig', () {
    test('redacts the key in toString and compares by value', () {
      const a = AiConfig(
        kind: AiProviderKind.openAiCompatible,
        baseUrl: 'u',
        model: 'm',
        apiKey: 'sk-secret',
      );
      expect(a.toString(), isNot(contains('sk-secret')));
      expect(a.hasApiKey, isTrue);
      expect(
        a,
        const AiConfig(
          kind: AiProviderKind.openAiCompatible,
          baseUrl: 'u',
          model: 'm',
          apiKey: 'sk-secret',
        ),
      );
      expect(a.hashCode, isNot(0));
      expect(
        AiProviderKind.fromName('x', AiProviderKind.mock),
        AiProviderKind.mock,
      );
      expect(const ModelInfo(id: 'a'), const ModelInfo(id: 'a'));
      expect(const ModelInfo(id: 'a').toString(), contains('a'));
    });
  });
}
