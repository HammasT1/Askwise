import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/ai_config.dart';
import '../../../../core/di/core_providers.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/routing/app_shell.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/utils/clipboard_helper.dart';
import '../../../../core/widgets/ambient_background.dart';
import '../../../../core/widgets/measure_size.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../conversations/presentation/controllers/conversations_controller.dart';
import '../../../conversations/presentation/widgets/conversation_actions_ui.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/chat_message.dart';
import '../controllers/chat_controller.dart';
import '../controllers/chat_state.dart';
import '../widgets/chat_app_bar.dart';
import '../widgets/chat_composer.dart';
import '../widgets/empty_chat_view.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_list.dart';
import '../widgets/message_skeleton.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();
  double _composerHeight = 96;

  ChatControllerProvider get _provider =>
      chatControllerProvider(widget.conversationId);
  ChatController get _controller => ref.read(_provider.notifier);

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _online => ref.read(isOnlineProvider).value ?? true;

  Future<void> _send([String? preset]) async {
    final text = preset ?? _input.text;
    if (text.trim().isEmpty || !_online) return;
    if (ref.read(_provider).isGenerating) return;
    if (preset == null) _input.clear();

    final result = await _controller.send(text);
    // Give the text back if it never left the device.
    if (result case Err(failure: ValidationFailure())
        when mounted && preset == null && _input.text.isEmpty) {
      _input.text = text;
    }
  }

  void _startEdit(ChatMessage message) {
    _controller.startEditing(message.id);
    _input
      ..text = message.content
      ..selection = TextSelection.collapsed(offset: message.content.length);
    _focus.requestFocus();
  }

  void _cancelEdit() {
    _controller.cancelEditing();
    _input.clear();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.chats);
    }
  }

  MessageActions _actionsFor(ChatState state, ChatMessage message) => (
    onCopy: () => ClipboardHelper.copy(context, message.content),
    onRegenerate: state.canRegenerate(message) && _online
        ? _controller.regenerate
        : null,
    onEdit: state.canEdit(message) && _online
        ? () => _startEdit(message)
        : null,
    onOpenSettings: () => context.go(Routes.settings),
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    final conversation = ref
        .watch(conversationProvider(widget.conversationId))
        .value;
    final online = ref.watch(isOnlineProvider).value ?? true;
    final settings = ref.watch(settingsControllerProvider);

    final title = conversation?.title ?? 'New chat';
    final subtitle = state.isGenerating
        ? 'Typing…'
        : settings.providerKind == AiProviderKind.mock
        ? 'Demo mode · responses are simulated'
        : settings.model;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: ChatAppBar(
        conversationId: widget.conversationId,
        title: title,
        avatarLabel: conversation?.title ?? '',
        subtitle: subtitle,
        showBack: !isTwoPane(context),
        onBack: _back,
        onRename: conversation == null
            ? null
            : () => ConversationActionsUi.rename(context, ref, conversation),
        onDelete: conversation == null
            ? null
            : () => ConversationActionsUi.delete(
                context,
                ref,
                conversation,
                openConversationId: widget.conversationId,
              ),
      ),
      body: Builder(
        builder: (context) {
          // Includes the app bar height because the body extends behind it.
          final topInset = MediaQuery.paddingOf(context).top;
          return Stack(
            children: [
              if (state.isEmpty)
                const Positioned.fill(child: AmbientBackground()),
              Positioned.fill(child: _content(state, online, topInset)),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: MeasureSize(
                  onChange: (size) {
                    if (mounted && size.height != _composerHeight) {
                      setState(() => _composerHeight = size.height);
                    }
                  },
                  child: ChatComposer(
                    controller: _input,
                    focusNode: _focus,
                    isOnline: online,
                    isGenerating: state.isGenerating,
                    isEditing: state.editingMessageId != null,
                    onSend: _send,
                    onStop: _controller.stop,
                    onCancelEdit: _cancelEdit,
                    banner: state.failure == null
                        ? null
                        : ComposerFailureBanner(
                            message: state.failure!.description,
                            onDismiss: _controller.dismissFailure,
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _content(ChatState state, bool online, double topInset) {
    if (state.isLoading) {
      return Padding(
        padding: EdgeInsets.only(top: topInset),
        child: const MessageSkeleton(),
      );
    }
    if (state.messages.isEmpty) {
      if (state.failure case final failure?) {
        return Padding(
          padding: EdgeInsets.only(top: topInset, bottom: _composerHeight),
          child: ErrorView(
            failure: failure,
            onRetry: () => ref.invalidate(_provider),
          ),
        );
      }
      return Padding(
        padding: EdgeInsets.only(top: topInset, bottom: _composerHeight),
        child: EmptyChatView(onSuggestion: _send, enabled: online),
      );
    }
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: MessageList(
        messages: state.messages,
        actionsFor: (m) => _actionsFor(state, m),
        topInset: topInset,
        bottomInset: _composerHeight,
        showPendingReply:
            state.isGenerating &&
            (state.messages.isEmpty || state.messages.last.isUser),
      ),
    );
  }
}
