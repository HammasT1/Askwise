// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversations_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Current (already debounced) search query.

@ProviderFor(ConversationSearch)
final conversationSearchProvider = ConversationSearchProvider._();

/// Current (already debounced) search query.
final class ConversationSearchProvider
    extends $NotifierProvider<ConversationSearch, String> {
  /// Current (already debounced) search query.
  ConversationSearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'conversationSearchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$conversationSearchHash();

  @$internal
  @override
  ConversationSearch create() => ConversationSearch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$conversationSearchHash() =>
    r'ce9bdffaee1a936e7c3d3073309edbc213be13ab';

/// Current (already debounced) search query.

abstract class _$ConversationSearch extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(conversationList)
final conversationListProvider = ConversationListProvider._();

final class ConversationListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Conversation>>,
          List<Conversation>,
          Stream<List<Conversation>>
        >
    with
        $FutureModifier<List<Conversation>>,
        $StreamProvider<List<Conversation>> {
  ConversationListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'conversationListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$conversationListHash();

  @$internal
  @override
  $StreamProviderElement<List<Conversation>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Conversation>> create(Ref ref) {
    return conversationList(ref);
  }
}

String _$conversationListHash() => r'06a96e8acaaa4ddde4f7afc1684ea983d159161a';

@ProviderFor(conversation)
final conversationProvider = ConversationFamily._();

final class ConversationProvider
    extends
        $FunctionalProvider<
          AsyncValue<Conversation?>,
          Conversation?,
          Stream<Conversation?>
        >
    with $FutureModifier<Conversation?>, $StreamProvider<Conversation?> {
  ConversationProvider._({
    required ConversationFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'conversationProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$conversationHash();

  @override
  String toString() {
    return r'conversationProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Conversation?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Conversation?> create(Ref ref) {
    final argument = this.argument as String;
    return conversation(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ConversationProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$conversationHash() => r'35ceede50b4bc2feaa64866218475094a0e0ee2d';

final class ConversationFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Conversation?>, String> {
  ConversationFamily._()
    : super(
        retry: null,
        name: r'conversationProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ConversationProvider call(String id) =>
      ConversationProvider._(argument: id, from: this);

  @override
  String toString() => r'conversationProvider';
}

/// Commands on conversations. Stateless: results are returned to the caller
/// (the UI shows snackbars), and lists update through the watch streams.

@ProviderFor(ConversationActions)
final conversationActionsProvider = ConversationActionsProvider._();

/// Commands on conversations. Stateless: results are returned to the caller
/// (the UI shows snackbars), and lists update through the watch streams.
final class ConversationActionsProvider
    extends $NotifierProvider<ConversationActions, void> {
  /// Commands on conversations. Stateless: results are returned to the caller
  /// (the UI shows snackbars), and lists update through the watch streams.
  ConversationActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'conversationActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$conversationActionsHash();

  @$internal
  @override
  ConversationActions create() => ConversationActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$conversationActionsHash() =>
    r'6586f92447818d8f20892c99669f5ae4eb072d0c';

/// Commands on conversations. Stateless: results are returned to the caller
/// (the UI shows snackbars), and lists update through the watch streams.

abstract class _$ConversationActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
