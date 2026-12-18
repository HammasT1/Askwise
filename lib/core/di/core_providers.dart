import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../database/app_database.dart';
import '../files/file_service.dart';
import '../network/connectivity_service.dart';
import '../storage/secure_store.dart';

part 'core_providers.g.dart';

/// Opened once in `bootstrap()` and injected via an override.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) =>
    throw UnimplementedError('appDatabaseProvider must be overridden');

@Riverpod(keepAlive: true)
SecureStore secureStore(Ref ref) => PlatformSecureStore();

@Riverpod(keepAlive: true)
ConnectivityService connectivityService(Ref ref) =>
    PlatformConnectivityService();

@Riverpod(keepAlive: true)
FileService fileService(Ref ref) => const PlatformFileService();

/// `true` while the device has a network route.
@Riverpod(keepAlive: true)
Stream<bool> isOnline(Ref ref) =>
    ref.watch(connectivityServiceProvider).watchOnline();
