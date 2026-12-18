import 'dart:async';

import 'package:dio/dio.dart';

import '../../../../core/config/ai_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/chat_chunk.dart';
import '../models/openai_dtos.dart';
import 'ai_provider.dart';

/// Offline provider that streams a canned, realistic answer word by word.
///
/// Used by default in debug builds and in every test. Prompts starting with
/// `/error` simulate failures so error states can be exercised:
/// `/error key`, `/error rate`, `/error network`, `/error server`.
final class MockAiProvider implements AiProvider {
  MockAiProvider({
    this.firstTokenDelay = const Duration(milliseconds: 450),
    this.tokenDelay = const Duration(milliseconds: 28),
  });

  /// Instant provider for tests.
  MockAiProvider.instant()
    : firstTokenDelay = Duration.zero,
      tokenDelay = Duration.zero;

  final Duration firstTokenDelay;
  final Duration tokenDelay;

  static const List<ModelInfo> models = [
    ModelInfo(id: 'askwise-mock-1', ownedBy: 'askwise'),
    ModelInfo(id: 'askwise-mock-fast', ownedBy: 'askwise'),
  ];

  static final RegExp _token = RegExp(r'\s*\S+');

  @override
  Stream<ChatChunk> streamCompletion(
    ChatRequest request,
    CancelToken token,
  ) async* {
    final prompt = request.messages
        .lastWhere(
          (m) => m.role == 'user',
          orElse: () => const ChatMessageDto(role: 'user', content: ''),
        )
        .content;

    await _wait(firstTokenDelay, token);
    if (token.isCancelled) return;

    final simulated = _simulatedError(prompt);
    if (simulated != null) throw simulated;

    final instructions = request.messages
        .where((m) => m.role == 'system')
        .firstOrNull
        ?.content;
    final reply =
        '${instructionsNote(instructions)}'
        '${compose(prompt, turn: request.messages.length)}';
    for (final match in _token.allMatches(reply)) {
      if (token.isCancelled) return;
      yield ChatChunk(delta: match.group(0)!);
      await _wait(tokenDelay, token);
    }
    if (!token.isCancelled) yield const ChatChunk(finishReason: 'stop');
  }

  @override
  Future<List<ModelInfo>> listModels() async => models;

  Future<void> _wait(Duration duration, CancelToken token) async {
    if (duration == Duration.zero) {
      await Future<void>.value();
      return;
    }
    await Future.any<void>([
      Future<void>.delayed(duration),
      token.whenCancel.then((_) {}),
    ]);
  }

  static Object? _simulatedError(String prompt) {
    final p = prompt.trim().toLowerCase();
    if (!p.startsWith('/error')) return null;
    final options = RequestOptions(path: '/chat/completions');
    if (p.contains('key') || p.contains('auth')) {
      return const AiStreamException(
        'Incorrect API key provided.',
        statusCode: 401,
      );
    }
    if (p.contains('rate')) {
      return const AiStreamException(
        'Rate limit reached for requests.',
        statusCode: 429,
      );
    }
    if (p.contains('network')) {
      return DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Simulated network failure',
      );
    }
    return const AiStreamException('Simulated server error', statusCode: 500);
  }

  /// A quoted line showing that custom instructions reached the provider;
  /// empty without them. Public for tests.
  static String instructionsNote(String? instructions) {
    final text = instructions?.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
    if (text.isEmpty) return '';
    final short = text.length > 80 ? '${text.substring(0, 80)}…' : text;
    return '> *Demo: following your instructions: “$short”*\n\n';
  }

  /// Picks a response shaped by the prompt. Public for tests.
  static String compose(String prompt, {int turn = 1}) {
    final p = prompt.toLowerCase();
    final topic = _topic(prompt);

    if (_hasAny(p, [
      'code',
      'function',
      'dart',
      'flutter',
      'implement',
      'snippet',
    ])) {
      return _codeAnswer(topic);
    }
    if (_hasAny(p, ['compare', 'vs', 'versus', 'table', 'difference'])) {
      return _tableAnswer(topic);
    }
    if (_hasAny(p, [
      'list',
      'ideas',
      'tips',
      'steps',
      'plan',
      'how do i',
      'how to',
    ])) {
      return _listAnswer(topic);
    }
    if (_hasAny(p, ['hello', 'hi ', 'hey']) || p.trim() == 'hi') {
      return 'Hi there! 👋 I\'m **Askwise**, running in *demo mode* right now, '
          'so my answers are simulated locally — nothing leaves your device.\n\n'
          'Try asking me for **a code example**, **a comparison table**, or '
          '**a step-by-step plan** to see how responses render. When you\'re '
          'ready, add an API key in **Settings** to talk to a real model.';
    }
    return _essayAnswer(topic, turn);
  }

  static bool _hasAny(String text, List<String> words) =>
      words.any(text.contains);

  static String _topic(String prompt) {
    final clean = prompt.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return 'your question';
    return clean.length > 60 ? '${clean.substring(0, 57)}…' : clean;
  }

  static String _codeAnswer(String topic) =>
      '''
Here's a clean, idiomatic starting point for **$topic**.

```dart
/// Debounces rapid calls so only the last one runs.
class Debouncer {
  Debouncer(this.delay);

  final Duration delay;
  Timer? _timer;

  void call(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() => _timer?.cancel();
}
```

### How it works
1. Each call **cancels** the pending timer.
2. A new timer starts with the full `delay`.
3. Only the *final* call in a burst actually runs.

Usage in a search field:

```dart
final debouncer = Debouncer(const Duration(milliseconds: 250));

TextField(
  onChanged: (query) => debouncer(() => search(query)),
);
```

> **Tip:** remember to call `dispose()` in your widget's `dispose` method to avoid leaking timers.''';

  static String _tableAnswer(String topic) =>
      '''
Here's a quick comparison to frame **$topic**:

| Aspect | Option A | Option B |
| --- | --- | --- |
| Learning curve | Gentle | Steeper |
| Performance | Good | Excellent |
| Ecosystem | Mature | Growing fast |
| Best for | Prototypes, small teams | Large, long-lived apps |

**Bottom line:** pick *Option A* when speed of delivery matters most, and *Option B* when you expect the codebase to grow and need stronger guarantees.''';

  static String _listAnswer(String topic) =>
      '''
Great question. Here's a practical plan for **$topic**:

1. **Clarify the goal** — write one sentence describing what "done" looks like.
2. **Break it down** — split the work into steps you can finish in under an hour.
3. **Start with the riskiest part** — it tells you early whether the plan holds.
4. **Ship a rough version** — feedback beats polish at this stage.
5. **Iterate** — refine based on what you learned, not what you guessed.

A few extra tips:
- Keep notes as you go; future-you will thank you.
- Timebox research to avoid analysis paralysis.
- Celebrate small wins to keep momentum. 🎉''';

  static String _essayAnswer(String topic, int turn) =>
      '''
${turn > 2 ? "Building on what we discussed, here's" : "Here's"} how I'd think about **$topic**.

### The short answer
It depends on your constraints, but a good default is to start simple, measure, and only add complexity when the data asks for it.

### Why
- **Simplicity compounds.** Fewer moving parts means fewer surprises and faster changes later.
- **Measurement beats intuition.** A quick experiment often settles debates that would otherwise take hours.
- **Reversibility matters.** Prefer decisions that are cheap to undo while you're still learning.

### What I'd do next
Write down the single most important question you need answered, then design the smallest test that could answer it. If you share more details, I can make this much more specific.

*(Demo mode — this answer was generated locally. Add an API key in Settings for real responses.)*''';
}
