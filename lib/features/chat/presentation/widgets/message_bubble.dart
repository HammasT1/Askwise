import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/chat_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/chat_message.dart';
import 'markdown_view.dart';
import 'streaming_indicators.dart';

/// Callbacks for message actions. Null means the action isn't available.
typedef MessageActions = ({
  VoidCallback onCopy,
  VoidCallback? onRegenerate,
  VoidCallback? onEdit,
  VoidCallback onOpenSettings,
});

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.actions,
  });

  final ChatMessage message;
  final MessageActions actions;

  Future<void> _showMenu(BuildContext context) async {
    await HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (sheet) {
        void run(VoidCallback action) {
          Navigator.pop(sheet);
          action();
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.content_copy_rounded),
                title: const Text('Copy'),
                onTap: () => run(actions.onCopy),
              ),
              if (actions.onRegenerate != null)
                ListTile(
                  leading: const Icon(Icons.refresh_rounded),
                  title: const Text('Regenerate'),
                  onTap: () => run(actions.onRegenerate!),
                ),
              if (actions.onEdit != null)
                ListTile(
                  leading: const Icon(Icons.edit_rounded),
                  title: const Text('Edit and resend'),
                  onTap: () => run(actions.onEdit!),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final maxBubble = (width * (message.isUser ? 0.8 : 0.92)).clamp(
      200.0,
      720.0,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.xs,
      ),
      child: message.isUser
          ? _UserMessage(
              message: message,
              maxWidth: maxBubble,
              onLongPress: () => _showMenu(context),
              onEdit: actions.onEdit,
            )
          : _AssistantMessage(
              message: message,
              maxWidth: maxBubble,
              onLongPress: message.isStreaming
                  ? null
                  : () => _showMenu(context),
              actions: actions,
            ),
    );
  }
}

class _UserMessage extends StatelessWidget {
  const _UserMessage({
    required this.message,
    required this.maxWidth,
    required this.onLongPress,
    required this.onEdit,
  });

  final ChatMessage message;
  final double maxWidth;
  final VoidCallback onLongPress;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final chat = ChatColors.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Semantics(
            label: 'You said',
            child: GestureDetector(
              onLongPress: onLongPress,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: chat.userBubbleGradient,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(Radii.lg),
                    topRight: Radius.circular(Radii.lg),
                    bottomLeft: Radius.circular(Radii.lg),
                    bottomRight: Radius.circular(Radii.xs),
                  ),
                  boxShadow: Elevations.shadow(
                    Elevations.low,
                    theme.brightness,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.md,
                    vertical: Spacing.sm,
                  ),
                  child: Text(
                    message.content,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: chat.onUserBubble,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onEdit != null)
              IconButton(
                tooltip: 'Edit message',
                iconSize: 18,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded),
              ),
            Padding(
              padding: const EdgeInsets.only(right: Spacing.xxs),
              child: Text(
                DateLabels.time(message.createdAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: chat.timestamp,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AssistantMessage extends StatelessWidget {
  const _AssistantMessage({
    required this.message,
    required this.maxWidth,
    required this.onLongPress,
    required this.actions,
  });

  final ChatMessage message;
  final double maxWidth;
  final VoidCallback? onLongPress;
  final MessageActions actions;

  @override
  Widget build(BuildContext context) {
    final chat = ChatColors.of(context);
    final hasContent = message.content.isNotEmpty;
    final failure = message.failure;

    Widget body;
    if (message.isStreaming && !hasContent) {
      body = const TypingIndicator();
    } else if (message.isStreaming) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkdownView(data: message.content),
          const SizedBox(height: Spacing.xxs),
          const BlinkingCursor(),
        ],
      );
    } else {
      body = MarkdownView(data: hasContent ? message.content : '_No content_');
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: ExcludeSemantics(child: BrandMark(size: 30)),
        ),
        const SizedBox(width: Spacing.sm),
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasContent || message.isStreaming)
                  Semantics(
                    label: 'Assistant said',
                    liveRegion: message.isStreaming,
                    child: GestureDetector(
                      onLongPress: onLongPress,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.md,
                          vertical: Spacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: chat.assistantBubble,
                          border: Border.all(color: chat.assistantBubbleBorder),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(Radii.xs),
                            topRight: Radius.circular(Radii.lg),
                            bottomLeft: Radius.circular(Radii.lg),
                            bottomRight: Radius.circular(Radii.lg),
                          ),
                        ),
                        child: body,
                      ),
                    ),
                  ),
                if (failure != null) ...[
                  if (hasContent) const SizedBox(height: Spacing.xs),
                  ErrorReplyCard(
                    failure: failure,
                    onRetry: actions.onRegenerate,
                    onOpenSettings: actions.onOpenSettings,
                  ),
                ],
                if (!message.isStreaming)
                  _AssistantFooter(message: message, actions: actions),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AssistantFooter extends StatelessWidget {
  const _AssistantFooter({required this.message, required this.actions});

  final ChatMessage message;
  final MessageActions actions;

  @override
  Widget build(BuildContext context) {
    final chat = ChatColors.of(context);
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: chat.timestamp);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: Spacing.xxs, right: Spacing.xs),
          child: Text(DateLabels.time(message.createdAt), style: style),
        ),
        if (message.isStopped) ...[
          Icon(Icons.stop_circle_outlined, size: 14, color: chat.timestamp),
          const SizedBox(width: 2),
          Text('Stopped', style: style),
        ],
        if (message.content.isNotEmpty)
          IconButton(
            tooltip: 'Copy reply',
            iconSize: 18,
            onPressed: actions.onCopy,
            icon: const Icon(Icons.content_copy_rounded),
          ),
        if (actions.onRegenerate != null && !message.hasError)
          IconButton(
            tooltip: 'Regenerate reply',
            iconSize: 18,
            onPressed: actions.onRegenerate,
            icon: const Icon(Icons.refresh_rounded),
          ),
      ],
    );
  }
}

/// Inline error for a failed reply, with retry and a settings shortcut for
/// key problems.
class ErrorReplyCard extends StatelessWidget {
  const ErrorReplyCard({
    super.key,
    required this.failure,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final Failure failure;
  final VoidCallback? onRetry;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final chat = ChatColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Spacing.md),
        decoration: BoxDecoration(
          color: chat.dangerSurface,
          borderRadius: Radii.lgAll,
          border: Border.all(
            color: chat.onDangerSurface.withValues(alpha: 0.18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(failure.icon, color: chat.onDangerSurface, size: 20),
                const SizedBox(width: Spacing.xs),
                Expanded(
                  child: Text(
                    failure.title,
                    style: text.titleSmall?.copyWith(
                      color: chat.onDangerSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.xxs),
            Text(
              failure.description,
              style: text.bodyMedium?.copyWith(color: chat.onDangerSurface),
            ),
            const SizedBox(height: Spacing.sm),
            Wrap(
              spacing: Spacing.xs,
              runSpacing: Spacing.xs,
              children: [
                if (onRetry != null)
                  FilledButton.tonalIcon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                  ),
                if (failure is UnauthorizedFailure)
                  OutlinedButton.icon(
                    onPressed: onOpenSettings,
                    icon: const Icon(Icons.key_rounded),
                    label: const Text('Open settings'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
