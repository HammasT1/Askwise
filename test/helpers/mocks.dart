import 'package:askwise_ai/features/chat/data/datasources/ai_provider.dart';
import 'package:askwise_ai/features/chat/data/datasources/ai_provider_resolver.dart';
import 'package:askwise_ai/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:askwise_ai/features/chat/data/models/openai_dtos.dart';
import 'package:askwise_ai/features/chat/domain/repositories/chat_repository.dart';
import 'package:askwise_ai/features/conversations/data/datasources/conversation_local_data_source.dart';
import 'package:askwise_ai/features/conversations/domain/repositories/conversation_repository.dart';
import 'package:askwise_ai/features/settings/domain/repositories/settings_repository.dart';
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';

class MockChatRepository extends Mock implements ChatRepository {}

class MockConversationRepository extends Mock
    implements ConversationRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockChatLocalDataSource extends Mock implements ChatLocalDataSource {}

class MockConversationLocalDataSource extends Mock
    implements ConversationLocalDataSource {}

class AiProviderMock extends Mock implements AiProvider {}

class MockAiProviderResolver extends Mock implements AiProviderResolver {}

class FakeChatRequest extends Fake implements ChatRequest {}

class FakeCancelToken extends Fake implements CancelToken {}
