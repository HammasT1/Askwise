import 'package:connectivity_plus/connectivity_plus.dart';

/// Reports whether the device has any network route.
abstract interface class ConnectivityService {
  Future<bool> isOnline();
  Stream<bool> watchOnline();
}

final class PlatformConnectivityService implements ConnectivityService {
  PlatformConnectivityService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static bool _online(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  @override
  Future<bool> isOnline() async {
    try {
      return _online(await _connectivity.checkConnectivity());
    } catch (_) {
      return true; // Unknown platform state: don't block the user.
    }
  }

  @override
  Stream<bool> watchOnline() async* {
    yield await isOnline();
    yield* _connectivity.onConnectivityChanged.map(_online).distinct();
  }
}

/// Always online. Used in tests and as a safe default.
final class AlwaysOnlineConnectivityService implements ConnectivityService {
  const AlwaysOnlineConnectivityService();

  @override
  Future<bool> isOnline() async => true;

  @override
  Stream<bool> watchOnline() => Stream.value(true);
}
