import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/config/env.dart';
import '../../../../core/theme/chat_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../core/widgets/pressable_scale.dart';

/// Glass composer pinned to the bottom of the chat.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isOnline,
    required this.isGenerating,
    required this.isEditing,
    required this.onSend,
    required this.onStop,
    required this.onCancelEdit,
    this.banner,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isOnline;
  final bool isGenerating;
  final bool isEditing;
  final VoidCallback onSend;
  final VoidCallback onStop;
  final VoidCallback onCancelEdit;

  /// Extra message shown above the input (e.g. a send failure).
  final Widget? banner;

  static bool get _enterSends =>
      kIsWeb ||
      switch (defaultTargetPlatform) {
        TargetPlatform.linux ||
        TargetPlatform.macOS ||
        TargetPlatform.windows => true,
        _ => false,
      };

  void _comingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GlassContainer(
      borderSides: const {AxisDirection.up},
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxChatContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.sm,
                Spacing.xs,
                Spacing.sm,
                Spacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSize(
                    duration: Durations2.medium,
                    curve: Curves2.emphasized,
                    alignment: Alignment.bottomCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isOnline) const OfflineBanner(),
                        if (isEditing) _EditingBar(onCancel: onCancelEdit),
                        ?banner,
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (FeatureFlags.attachments)
                        IconButton(
                          tooltip: 'Add attachment',
                          onPressed: isOnline
                              ? () => _comingSoon(context, 'Attachments')
                              : null,
                          icon: const Icon(Icons.add_circle_outline_rounded),
                        ),
                      Expanded(
                        child: CallbackShortcuts(
                          bindings: {
                            if (_enterSends)
                              const SingleActivator(LogicalKeyboardKey.enter):
                                  onSend,
                          },
                          child: TextField(
                            key: const ValueKey('composer-input'),
                            controller: controller,
                            focusNode: focusNode,
                            enabled: isOnline,
                            minLines: 1,
                            maxLines: 6,
                            keyboardType: TextInputType.multiline,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: isOnline
                                  ? (isEditing
                                        ? 'Edit your message…'
                                        : 'Message Askwise…')
                                  : 'Offline — reconnect to send',
                              fillColor: scheme.surface.withValues(alpha: 0.7),
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(Radii.lg),
                                ),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(Radii.lg),
                                ),
                                borderSide: BorderSide(
                                  color: scheme.outlineVariant,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(Radii.lg),
                                ),
                                borderSide: BorderSide(
                                  color: scheme.primary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: Spacing.xxs),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: controller,
                        builder: (context, value, _) {
                          final hasText = value.text.trim().isNotEmpty;
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (FeatureFlags.voiceInput &&
                                  !hasText &&
                                  !isGenerating)
                                IconButton(
                                  tooltip: 'Voice input',
                                  onPressed: isOnline
                                      ? () =>
                                            _comingSoon(context, 'Voice input')
                                      : null,
                                  icon: const Icon(Icons.mic_none_rounded),
                                ),
                              SendButton(
                                isGenerating: isGenerating,
                                canSend: hasText && isOnline,
                                onSend: onSend,
                                onStop: onStop,
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Morphs between send (gradient arrow), stop (square) and disabled.
class SendButton extends StatelessWidget {
  const SendButton({
    super.key,
    required this.isGenerating,
    required this.canSend,
    required this.onSend,
    required this.onStop,
  });

  final bool isGenerating;
  final bool canSend;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (key, tooltip, icon, onPressed) = isGenerating
        ? ('stop', 'Stop generating', Icons.stop_rounded, onStop)
        : (
            'send',
            'Send message',
            Icons.arrow_upward_rounded,
            canSend ? onSend : null,
          );
    final active = onPressed != null;

    return PressableScale(
      enabled: active,
      child: Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          enabled: active,
          label: tooltip,
          child: AnimatedContainer(
            duration: Durations2.medium,
            curve: Curves2.emphasized,
            width: kMinTouchTarget,
            height: kMinTouchTarget,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: !isGenerating && active
                  ? AppPalette.accentGradient
                  : null,
              color: isGenerating
                  ? scheme.onSurface
                  : (active ? null : scheme.surfaceContainerHigh),
            ),
            child: Material(
              type: MaterialType.transparency,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: ValueKey('$key-button'),
                onTap: onPressed,
                child: AnimatedSwitcher(
                  duration: Durations2.fast,
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Icon(
                    icon,
                    key: ValueKey(key),
                    color: isGenerating
                        ? scheme.surface
                        : (active ? Colors.white : scheme.onSurfaceVariant),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = ChatColors.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const ValueKey('offline-banner'),
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: Spacing.xs),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: Spacing.xs,
        ),
        decoration: BoxDecoration(
          color: chat.dangerSurface,
          borderRadius: Radii.mdAll,
        ),
        child: Row(
          children: [
            Icon(Icons.wifi_off_rounded, size: 18, color: chat.onDangerSurface),
            const SizedBox(width: Spacing.xs),
            Expanded(
              child: Text(
                'You\'re offline. Your chats are saved on this device; '
                'reconnect to send messages.',
                style: text.bodySmall?.copyWith(color: chat.onDangerSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditingBar extends StatelessWidget {
  const _EditingBar({required this.onCancel});

  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.xs),
      padding: const EdgeInsets.only(left: Spacing.sm),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.10),
        borderRadius: Radii.mdAll,
      ),
      child: Row(
        children: [
          Icon(Icons.edit_rounded, size: 18, color: scheme.primary),
          const SizedBox(width: Spacing.xs),
          Expanded(
            child: Text(
              'Editing your last message',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: scheme.primary),
            ),
          ),
          IconButton(
            tooltip: 'Cancel editing',
            onPressed: onCancel,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

/// Dismissible strip for failures not tied to a message.
class ComposerFailureBanner extends StatelessWidget {
  const ComposerFailureBanner({
    super.key,
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final chat = ChatColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.xs),
      padding: const EdgeInsets.only(left: Spacing.sm),
      decoration: BoxDecoration(
        color: chat.dangerSurface,
        borderRadius: Radii.mdAll,
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: chat.onDangerSurface,
          ),
          const SizedBox(width: Spacing.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: chat.onDangerSurface),
            ),
          ),
          IconButton(
            tooltip: 'Dismiss error',
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, color: chat.onDangerSurface),
          ),
        ],
      ),
    );
  }
}
