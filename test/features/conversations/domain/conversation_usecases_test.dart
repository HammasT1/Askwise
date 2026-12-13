import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/features/conversations/domain/entities/conversation.dart';
import 'package:askwise_ai/features/conversations/domain/usecases/conversation_usecases.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_app.dart';

void main() {
  late FakeConversationRepository repo;

  setUp(() {
    repo = FakeConversationRepository([
      Conversation(
        id: 'a',
        title: 'Alpha',
        createdAt: testNow,
        updatedAt: testNow,
      ),
    ]);
  });

  test(
    'RenameConversation trims, collapses whitespace and validates',
    () async {
      final rename = RenameConversation(repo);
      expect(
        (await rename('a', '   ')).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect(
        (await rename('a', 'x' * 200)).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect((await rename('a', '  New \n  name ')).isOk, isTrue);
      expect(repo.live.single.title, 'New name');
    },
  );

  test('delete, restore and purge', () async {
    await DeleteConversation(repo)('a');
    expect(repo.isSoftDeleted('a'), isTrue);
    await RestoreConversation(repo)('a');
    expect(repo.isSoftDeleted('a'), isFalse);
    await DeleteConversation(repo)('a');
    await PurgeDeletedConversations(repo)(id: 'a');
    expect(repo.exists('a'), isFalse);
  });

  test('watch use cases trim the query', () async {
    final list = await WatchConversations(repo)(query: '  alp ').first;
    expect(list.valueOrNull!.single.id, 'a');
    final one = await WatchConversation(repo)('a').first;
    expect(one.valueOrNull!.title, 'Alpha');
  });
}
