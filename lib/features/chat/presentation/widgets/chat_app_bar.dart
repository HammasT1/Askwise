import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../conversations/presentation/widgets/conversation_avatar.dart';

/// Translucent app bar that content scrolls beneath.
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({
    super.key,
    required this.conversationId,
    required this.title,
    this.avatarLabel,
    required this.subtitle,
    required this.showBack,
    required this.onBack,
    this.onOptions,
    this.onRename,
    this.onCopyMarkdown,
    this.onExport,
    this.onDelete,
  });

  final String conversationId;
  final String title;

  /// Text for the avatar initial; empty shows a neutral chat icon.
  final String? avatarLabel;
  final String subtitle;
  final bool showBack;
  final VoidCallback onBack;
  final VoidCallback? onOptions;
  final VoidCallback? onRename;
  final VoidCallback? onCopyMarkdown;
  final VoidCallback? onExport;
  final VoidCallback? onDelete;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 8);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassContainer(
      borderSides: const {AxisDirection.down},
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: preferredSize.height,
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  tooltip: 'Back to chats',
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                )
              else
                const SizedBox(width: Spacing.md),
              ConversationAvatar(
                id: conversationId,
                title: avatarLabel ?? title,
                size: 36,
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    // Plain Text: a keyed AnimatedSwitcher breaks when the
                    // subtitle flips back within its transition.
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              if (onOptions != null)
                IconButton(
                  tooltip: 'Chat settings',
                  onPressed: onOptions,
                  icon: const Icon(Icons.tune_rounded),
                ),
              if (onRename != null || onDelete != null)
                PopupMenuButton<VoidCallback>(
                  tooltip: 'Chat options',
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (action) => action(),
                  itemBuilder: (context) => [
                    if (onRename != null)
                      PopupMenuItem(
                        value: onRename,
                        child: const ListTile(
                          leading: Icon(
                            Icons.drive_file_rename_outline_rounded,
                          ),
                          title: Text('Rename'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    if (onCopyMarkdown != null)
                      PopupMenuItem(
                        value: onCopyMarkdown,
                        child: const ListTile(
                          leading: Icon(Icons.content_copy_rounded),
                          title: Text('Copy as Markdown'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    if (onExport != null)
                      PopupMenuItem(
                        value: onExport,
                        child: const ListTile(
                          leading: Icon(Icons.file_download_outlined),
                          title: Text('Export as Markdown'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    if (onDelete != null)
                      PopupMenuItem(
                        value: onDelete,
                        child: ListTile(
                          leading: Icon(
                            Icons.delete_outline_rounded,
                            color: theme.colorScheme.error,
                          ),
                          title: Text(
                            'Delete',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                  ],
                ),
              const SizedBox(width: Spacing.xxs),
            ],
          ),
        ),
      ),
    );
  }
}
