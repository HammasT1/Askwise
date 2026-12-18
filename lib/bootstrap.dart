import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/di/core_providers.dart';
import 'core/network/connectivity_service.dart';
import 'core/storage/secure_store.dart';
import 'features/backup/data/backup_local_data_source.dart';
import 'features/backup/data/backup_repository_impl.dart';
import 'features/backup/domain/backup_providers.dart';
import 'features/chat/data/datasources/ai_provider_resolver.dart';
import 'features/chat/data/datasources/chat_local_data_source.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/domain/chat_providers.dart';
import 'features/conversations/data/datasources/conversation_local_data_source.dart';
import 'features/conversations/data/repositories/conversation_repository_impl.dart';
import 'features/conversations/domain/conversation_providers.dart';
import 'features/settings/data/datasources/settings_local_data_source.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/domain/entities/app_settings.dart';
import 'features/settings/domain/settings_providers.dart';
import 'features/settings/presentation/controllers/settings_controller.dart';

/// Composition root: the only place that knows concrete data-layer classes.
/// Everything else depends on domain interfaces through providers.
final class AppGraph {
  AppGraph._({
    required this.database,
    required this.secureStore,
    required this.connectivity,
    required this.settings,
    required this.conversations,
    required this.chat,
    required this.backup,
  });

  factory AppGraph.build({
    required AppDatabase database,
    required SecureStore secureStore,
    ConnectivityService connectivity = const AlwaysOnlineConnectivityService(),
    AiProviderFactory aiFactory = AiProviderResolver.defaultFactory,
  }) {
    // The resolver needs settings (for the config) and settings need the
    // resolver (to list models); the closure breaks the cycle.
    late final AiProviderResolver resolver;
    final settings = SettingsRepositoryImpl(
      local: SettingsLocalDataSource(database, secureStore),
      listModels: () async => (await resolver.resolve()).provider.listModels(),
    );
    resolver = AiProviderResolver(
      loadConfig: settings.readAiConfig,
      factory: aiFactory,
    );
    return AppGraph._(
      database: database,
      secureStore: secureStore,
      connectivity: connectivity,
      settings: settings,
      conversations: ConversationRepositoryImpl(
        ConversationLocalDataSource(database),
      ),
      chat: ChatRepositoryImpl(
        local: ChatLocalDataSource(database),
        resolver: resolver,
      ),
      backup: BackupRepositoryImpl(BackupLocalDataSource(database)),
    );
  }

  final AppDatabase database;
  final SecureStore secureStore;
  final ConnectivityService connectivity;
  final SettingsRepositoryImpl settings;
  final ConversationRepositoryImpl conversations;
  final ChatRepositoryImpl chat;
  final BackupRepositoryImpl backup;

  List<Override> overrides({required AppSettings initialSettings}) => [
    appDatabaseProvider.overrideWithValue(database),
    secureStoreProvider.overrideWithValue(secureStore),
    connectivityServiceProvider.overrideWithValue(connectivity),
    settingsRepositoryProvider.overrideWithValue(settings),
    conversationRepositoryProvider.overrideWithValue(conversations),
    chatRepositoryProvider.overrideWithValue(chat),
    backupRepositoryProvider.overrideWithValue(backup),
    initialSettingsProvider.overrideWithValue(initialSettings),
  ];
}

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final graph = AppGraph.build(
    database: AppDatabase.open(),
    secureStore: await _openSecureStore(),
    connectivity: PlatformConnectivityService(),
  );

  final settings = (await graph.settings.load()).fold(
    (s) => s,
    (_) => AppSettings.defaults(),
  );
  // Replies cut off by the app exiting are shown as stopped. Awaited so it
  // finishes before the UI can start a new reply.
  await graph.chat.recoverInterruptedReplies();
  // Finish any deletes whose undo window closed when the app was killed.
  unawaited(graph.conversations.purgeDeleted());

  runApp(
    ProviderScope(
      overrides: graph.overrides(initialSettings: settings),
      // Failures are values here, and network retries are handled by the
      // dio retry policy, so provider-level auto-retry is disabled.
      retry: (_, _) => null,
      child: const AskwiseApp(),
    ),
  );
}

/// Falls back to an in-memory store when the platform keystore is missing
/// (e.g. Linux without a Secret Service). The key then lasts one session.
Future<SecureStore> _openSecureStore() async {
  final store = PlatformSecureStore();
  try {
    await store.read('askwise.probe').timeout(const Duration(seconds: 3));
    return store;
  } catch (error) {
    developer.log(
      'Secure storage unavailable, using in-memory fallback',
      name: 'askwise',
      error: error.runtimeType,
    );
    return InMemorySecureStore();
  }
}
