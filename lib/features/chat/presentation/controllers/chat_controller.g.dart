// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// UI update interval while streaming. Overridable in tests.

@ProviderFor(streamThrottle)
final streamThrottleProvider = StreamThrottleProvider._();

/// UI update interval while streaming. Overridable in tests.

final class StreamThrottleProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  /// UI update interval while streaming. Overridable in tests.
  StreamThrottleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'streamThrottleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$streamThrottleHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return streamThrottle(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$streamThrottleHash() => r'e1e70855fb4da3ba725eee88b11fe905958691ff';

/// Per-conversation chat state and commands.
///
/// Orchestrates domain use cases; it holds no business rules of its own
/// beyond UI concerns (throttling, keeping alive while streaming).

@ProviderFor(ChatController)
final chatControllerProvider = ChatControllerFamily._();

/// Per-conversation chat state and commands.
///
/// Orchestrates domain use cases; it holds no business rules of its own
/// beyond UI concerns (throttling, keeping alive while streaming).
final class ChatControllerProvider
    extends $NotifierProvider<ChatController, ChatState> {
  /// Per-conversation chat state and commands.
  ///
  /// Orchestrates domain use cases; it holds no business rules of its own
  /// beyond UI concerns (throttling, keeping alive while streaming).
  ChatControllerProvider._({
    required ChatControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'chatControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$chatControllerHash();

  @override
  String toString() {
    return r'chatControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChatController create() => ChatController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChatState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ChatControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatControllerHash() => r'aa9fc1448acf55a27bcb91a2eb53102baef6fb6b';

/// Per-conversation chat state and commands.
///
/// Orchestrates domain use cases; it holds no business rules of its own
/// beyond UI concerns (throttling, keeping alive while streaming).

final class ChatControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ChatController,
          ChatState,
          ChatState,
          ChatState,
          String
        > {
  ChatControllerFamily._()
    : super(
        retry: null,
        name: r'chatControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Per-conversation chat state and commands.
  ///
  /// Orchestrates domain use cases; it holds no business rules of its own
  /// beyond UI concerns (throttling, keeping alive while streaming).

  ChatControllerProvider call(String conversationId) =>
      ChatControllerProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'chatControllerProvider';
}

/// Per-conversation chat state and commands.
///
/// Orchestrates domain use cases; it holds no business rules of its own
/// beyond UI concerns (throttling, keeping alive while streaming).

abstract class _$ChatController extends $Notifier<ChatState> {
  late final _$args = ref.$arg as String;
  String get conversationId => _$args;

  ChatState build(String conversationId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChatState, ChatState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ChatState, ChatState>,
              ChatState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
