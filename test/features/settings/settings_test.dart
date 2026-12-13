import 'package:askwise_ai/core/config/ai_config.dart';
import 'package:askwise_ai/core/config/env.dart';
import 'package:askwise_ai/core/database/app_database.dart';
import 'package:askwise_ai/core/error/failure.dart';
import 'package:askwise_ai/core/error/result.dart';
import 'package:askwise_ai/core/storage/secure_store.dart';
import 'package:askwise_ai/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:askwise_ai/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:askwise_ai/features/settings/domain/entities/app_settings.dart';
import 'package:askwise_ai/features/settings/domain/usecases/settings_usecases.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

class ThrowingSecureStore implements SecureStore {
  @override
  Future<void> delete(String key) => throw StateError('no keyring');
  @override
  Future<String?> read(String key) => throw StateError('no keyring');
  @override
  Future<void> write(String key, String value) =>
      throw StateError('no keyring');
}

void main() {
  group('SettingsRepositoryImpl', () {
    late AppDatabase db;
    late InMemorySecureStore secure;
    late SettingsRepositoryImpl repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      secure = InMemorySecureStore();
      repo = SettingsRepositoryImpl(
        local: SettingsLocalDataSource(db, secure),
        listModels: () async => const [ModelInfo(id: 'm')],
      );
    });
    tearDown(() => db.close());

    test('loads defaults on first run', () async {
      final s = (await repo.load()).valueOrNull!;
      expect(s, AppSettings.defaults());
      expect(s.onboardingComplete, isFalse);
      expect(s.hasApiKey, isFalse);
    });

    test('persists settings; base URL goes to secure storage', () async {
      final next = AppSettings.defaults().copyWith(
        themeMode: AppThemeMode.dark,
        providerKind: AiProviderKind.openAiCompatible,
        baseUrl: 'https://proxy.test/v1',
        model: 'gpt-x',
        onboardingComplete: true,
      );
      await repo.save(next);
      expect(
        await secure.read(SettingsLocalDataSource.baseUrlKey),
        'https://proxy.test/v1',
      );
      final rows = await db.select(db.keyValues).get();
      expect(
        rows.map((r) => r.value),
        isNot(contains('https://proxy.test/v1')),
      );
      expect((await repo.load()).valueOrNull, next);
    });

    test(
      'API key lives only in secure storage and is reflected as hasApiKey',
      () async {
        await repo.saveApiKey('sk-secret-123');
        expect(
          await secure.read(SettingsLocalDataSource.apiKeyKey),
          'sk-secret-123',
        );
        expect((await repo.load()).valueOrNull!.hasApiKey, isTrue);
        final config = (await repo.readAiConfig()).valueOrNull!;
        expect(config.apiKey, 'sk-secret-123');
        await repo.deleteApiKey();
        expect((await repo.load()).valueOrNull!.hasApiKey, isFalse);
        final rows = await db.select(db.keyValues).get();
        expect(rows.map((r) => r.value), isNot(contains('sk-secret-123')));
      },
    );

    test('lists models and clears conversations', () async {
      expect((await repo.listModels()).valueOrNull!.single.id, 'm');
      expect(await repo.clearConversations(), const Ok(unit));
    });

    test('secure storage errors become StorageFailure', () async {
      final broken = SettingsRepositoryImpl(
        local: SettingsLocalDataSource(db, ThrowingSecureStore()),
        listModels: () async => throw const NetworkFailure(),
      );
      expect((await broken.load()).failureOrNull, isA<StorageFailure>());
      expect(
        (await broken.saveApiKey('k')).failureOrNull,
        isA<StorageFailure>(),
      );
      expect(
        (await broken.deleteApiKey()).failureOrNull,
        isA<StorageFailure>(),
      );
      expect(
        (await broken.save(AppSettings.defaults())).failureOrNull,
        isA<StorageFailure>(),
      );
      expect(
        (await broken.readAiConfig()).failureOrNull,
        isA<StorageFailure>(),
      );
      expect((await broken.listModels()).failureOrNull, isA<NetworkFailure>());
    });
  });

  group('settings use cases', () {
    late MockSettingsRepository repo;
    setUpAll(() => registerFallbackValue(AppSettings.defaults()));
    setUp(() {
      repo = MockSettingsRepository();
      when(() => repo.save(any())).thenAnswer((_) async => const Ok(unit));
      when(() => repo.saveApiKey(any()))
          .thenAnswer((_) async => const Ok(unit));
    });

    test('normalizeBaseUrl', () {
      expect(
        UpdateSettings.normalizeBaseUrl(' https://api.x.com/v1/// '),
        'https://api.x.com/v1',
      );
      expect(
        UpdateSettings.normalizeBaseUrl('http://localhost:11434/v1'),
        'http://localhost:11434/v1',
      );
      expect(UpdateSettings.normalizeBaseUrl('ftp://x'), isNull);
      expect(UpdateSettings.normalizeBaseUrl('not a url'), isNull);
      expect(UpdateSettings.normalizeBaseUrl('https://'), isNull);
    });

    test('UpdateSettings validates and saves the cleaned value', () async {
      final update = UpdateSettings(repo);
      final r = await update(
        AppSettings.defaults().copyWith(
          baseUrl: 'https://a.b/v1/',
          model: ' m ',
        ),
      );
      expect(r.valueOrNull!.baseUrl, 'https://a.b/v1');
      expect(r.valueOrNull!.model, 'm');
      expect(
        (await update(AppSettings.defaults().copyWith(baseUrl: 'x')))
            .failureOrNull,
        isA<ValidationFailure>(),
      );
      expect(
        (await update(AppSettings.defaults().copyWith(model: ' ')))
            .failureOrNull,
        isA<ValidationFailure>(),
      );
    });

    test('SaveApiKey rejects obviously invalid keys and trims', () async {
      final save = SaveApiKey(repo);
      expect((await save('short')).failureOrNull, isA<ValidationFailure>());
      expect(
        (await save('sk-has space')).failureOrNull,
        isA<ValidationFailure>(),
      );
      expect((await save('  sk-valid-key-123  ')).isOk, isTrue);
      verify(() => repo.saveApiKey('sk-valid-key-123')).called(1);
    });

    test('pass-through use cases', () async {
      when(() => repo.load())
          .thenAnswer((_) async => Ok(AppSettings.defaults()));
      when(() => repo.deleteApiKey()).thenAnswer((_) async => const Ok(unit));
      when(() => repo.listModels()).thenAnswer((_) async => const Ok([]));
      when(() => repo.clearConversations())
          .thenAnswer((_) async => const Ok(unit));
      expect((await LoadSettings(repo)()).isOk, isTrue);
      expect((await DeleteApiKey(repo)()).isOk, isTrue);
      expect((await ListModels(repo)()).isOk, isTrue);
      expect((await ClearAllData(repo)()).isOk, isTrue);
    });

    test('AppSettings helpers', () {
      final s = AppSettings.defaults();
      expect(s.providerKind, Env.defaultProviderKind);
      expect(
        s.copyWith(providerKind: AiProviderKind.openAiCompatible).needsApiKey,
        isTrue,
      );
      expect(AppThemeMode.fromName('dark'), AppThemeMode.dark);
      expect(AppThemeMode.fromName(null), AppThemeMode.system);
    });
  });
}
