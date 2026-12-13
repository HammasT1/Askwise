import 'package:askwise_ai/core/di/core_providers.dart';
import 'package:askwise_ai/core/network/connectivity_service.dart';
import 'package:askwise_ai/core/storage/secure_store.dart';
import 'package:askwise_ai/core/theme/app_theme.dart';
import 'package:askwise_ai/core/widgets/glass_container.dart';
import 'package:askwise_ai/features/chat/domain/chat_providers.dart';
import 'package:askwise_ai/features/chat/presentation/controllers/chat_controller.dart';
import 'package:askwise_ai/features/conversations/domain/conversation_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'fakes.dart';

/// A fixed clock so timestamps and day headers are deterministic.
final DateTime testNow = DateTime(2026, 3, 14, 10, 30);

/// Monotonic clock starting at [testNow].
DateTime Function() steppingClock() {
  var tick = 0;
  return () => testNow.add(Duration(seconds: tick++));
}

/// Sequential ids: id-0, id-1, ...
String Function() sequentialIds() {
  var n = 0;
  return () => 'id-${n++}';
}

/// Controllable connectivity for offline tests.
class FakeConnectivity implements ConnectivityService {
  FakeConnectivity({this.online = true});

  bool online;

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> watchOnline() => Stream.value(online);
}

List<Override> testOverrides({
  required FakeChatRepository chat,
  required FakeConversationRepository conversations,
  ConnectivityService connectivity = const AlwaysOnlineConnectivityService(),
}) => [
  chatRepositoryProvider.overrideWithValue(chat),
  conversationRepositoryProvider.overrideWithValue(conversations),
  connectivityServiceProvider.overrideWithValue(connectivity),
  secureStoreProvider.overrideWithValue(InMemorySecureStore()),
  clockProvider.overrideWithValue(steppingClock()),
  idGeneratorProvider.overrideWithValue(sequentialIds()),
  streamThrottleProvider.overrideWithValue(Duration.zero),
];

/// Wraps [child] in the app theme with blur disabled (cheaper and
/// deterministic in tests).
Widget themed(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? AppTheme.light(),
  home: GlassSettings(enabled: false, child: child),
);
