import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/ids.dart';
import '../../conversations/domain/conversation_providers.dart';
import 'repositories/chat_repository.dart';
import 'usecases/cancel_reply.dart';
import 'usecases/edit_message.dart';
import 'usecases/get_messages.dart';
import 'usecases/regenerate_reply.dart';
import 'usecases/send_message.dart';
import 'usecases/stream_reply.dart';

part 'chat_providers.g.dart';

/// Override point, see `conversationRepositoryProvider`.
@Riverpod(keepAlive: true)
ChatRepository chatRepository(Ref ref) =>
    throw UnimplementedError('chatRepositoryProvider not overridden');

@Riverpod(keepAlive: true)
Clock clock(Ref ref) => systemClock;

@Riverpod(keepAlive: true)
IdGenerator idGenerator(Ref ref) => generateId;

@riverpod
GetMessages getMessagesUseCase(Ref ref) =>
    GetMessages(ref.watch(chatRepositoryProvider));

@riverpod
SendMessage sendMessageUseCase(Ref ref) => SendMessage(
  ref.watch(chatRepositoryProvider),
  ref.watch(conversationRepositoryProvider),
  clock: ref.watch(clockProvider),
  idGenerator: ref.watch(idGeneratorProvider),
);

@riverpod
StreamReply streamReplyUseCase(Ref ref) => StreamReply(
  ref.watch(chatRepositoryProvider),
  ref.watch(conversationRepositoryProvider),
  clock: ref.watch(clockProvider),
  idGenerator: ref.watch(idGeneratorProvider),
);

@riverpod
CancelReply cancelReplyUseCase(Ref ref) =>
    CancelReply(ref.watch(chatRepositoryProvider));

@riverpod
RegenerateReply regenerateReplyUseCase(Ref ref) => RegenerateReply(
  ref.watch(chatRepositoryProvider),
  ref.watch(streamReplyUseCaseProvider),
);

@riverpod
EditMessage editMessageUseCase(Ref ref) => EditMessage(
  ref.watch(chatRepositoryProvider),
  ref.watch(sendMessageUseCaseProvider),
);
