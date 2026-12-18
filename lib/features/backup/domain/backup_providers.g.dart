// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Override point, see `conversationRepositoryProvider`.

@ProviderFor(backupRepository)
final backupRepositoryProvider = BackupRepositoryProvider._();

/// Override point, see `conversationRepositoryProvider`.

final class BackupRepositoryProvider
    extends
        $FunctionalProvider<
          BackupRepository,
          BackupRepository,
          BackupRepository
        >
    with $Provider<BackupRepository> {
  /// Override point, see `conversationRepositoryProvider`.
  BackupRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupRepositoryHash();

  @$internal
  @override
  $ProviderElement<BackupRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupRepository create(Ref ref) {
    return backupRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupRepository>(value),
    );
  }
}

String _$backupRepositoryHash() => r'3e0eefb2a027c160febccd17c2254a79119e68da';

@ProviderFor(exportBackupUseCase)
final exportBackupUseCaseProvider = ExportBackupUseCaseProvider._();

final class ExportBackupUseCaseProvider
    extends $FunctionalProvider<ExportBackup, ExportBackup, ExportBackup>
    with $Provider<ExportBackup> {
  ExportBackupUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportBackupUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exportBackupUseCaseHash();

  @$internal
  @override
  $ProviderElement<ExportBackup> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExportBackup create(Ref ref) {
    return exportBackupUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportBackup value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportBackup>(value),
    );
  }
}

String _$exportBackupUseCaseHash() =>
    r'3353182d3248084c337a89d84df094ff7d22fd73';

@ProviderFor(importBackupUseCase)
final importBackupUseCaseProvider = ImportBackupUseCaseProvider._();

final class ImportBackupUseCaseProvider
    extends $FunctionalProvider<ImportBackup, ImportBackup, ImportBackup>
    with $Provider<ImportBackup> {
  ImportBackupUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'importBackupUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$importBackupUseCaseHash();

  @$internal
  @override
  $ProviderElement<ImportBackup> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ImportBackup create(Ref ref) {
    return importBackupUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImportBackup value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImportBackup>(value),
    );
  }
}

String _$importBackupUseCaseHash() =>
    r'7c9e048c62577ed0e41b100f412a286cb7cab1da';

@ProviderFor(exportConversationMarkdownUseCase)
final exportConversationMarkdownUseCaseProvider =
    ExportConversationMarkdownUseCaseProvider._();

final class ExportConversationMarkdownUseCaseProvider
    extends
        $FunctionalProvider<
          ExportConversationMarkdown,
          ExportConversationMarkdown,
          ExportConversationMarkdown
        >
    with $Provider<ExportConversationMarkdown> {
  ExportConversationMarkdownUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportConversationMarkdownUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() =>
      _$exportConversationMarkdownUseCaseHash();

  @$internal
  @override
  $ProviderElement<ExportConversationMarkdown> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExportConversationMarkdown create(Ref ref) {
    return exportConversationMarkdownUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportConversationMarkdown value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportConversationMarkdown>(value),
    );
  }
}

String _$exportConversationMarkdownUseCaseHash() =>
    r'e97824983b936817146b30aa4db0a10cf5efafba';
