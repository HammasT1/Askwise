import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/result.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../backup/presentation/backup_actions_ui.dart';
import '../../domain/entities/conversation.dart';
import '../controllers/conversations_controller.dart';

/// UI flows for conversation commands. They only collect input and show
/// feedback; the work happens in [ConversationActions].
abstract final class ConversationActionsUi {
  static Future<void> rename(
    BuildContext context,
    WidgetRef ref,
    Conversation conversation,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final title = await showDialog<String>(
      context: context,
      builder: (_) => RenameDialog(initial: conversation.title),
    );
    if (title == null || title == conversation.title) return;
    final result = await ref
        .read(conversationActionsProvider.notifier)
        .rename(conversation.id, title);
    if (result case Err(:final failure)) {
      messenger.showSnackBar(SnackBar(content: Text(failure.description)));
    }
  }

  /// Soft-deletes and offers undo. The delete becomes permanent when the
  /// snackbar closes any way other than the Undo action.
  static Future<void> delete(
    BuildContext context,
    WidgetRef ref,
    Conversation conversation, {
    String? openConversationId,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final actions = ref.read(conversationActionsProvider.notifier);

    final result = await actions.delete(conversation.id);
    if (result case Err(:final failure)) {
      messenger.showSnackBar(SnackBar(content: Text(failure.description)));
      return;
    }
    if (openConversationId == conversation.id) router.go(Routes.chats);

    messenger.hideCurrentSnackBar();
    final reason = await messenger
        .showSnackBar(
          SnackBar(
            content: Text(
              'Deleted “${conversation.title}”',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            duration: const Duration(seconds: 5),
            // Action snackbars persist by default; this one must time out
            // so the delete gets committed.
            persist: false,
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => actions.undoDelete(conversation.id),
            ),
          ),
        )
        .closed;
    if (reason != SnackBarClosedReason.action) {
      await actions.commitDelete(conversation.id);
    }
  }

  static Future<void> showMenuSheet(
    BuildContext context,
    WidgetRef ref,
    Conversation conversation, {
    String? openConversationId,
  }) async {
    Haptics.medium();
    final choice = await showModalBottomSheet<_MenuChoice>(
      context: context,
      useRootNavigator: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.drive_file_rename_outline_rounded),
              title: const Text('Rename'),
              onTap: () => Navigator.pop(context, _MenuChoice.rename),
            ),
            ListTile(
              leading: const Icon(Icons.file_download_outlined),
              title: const Text('Export as Markdown'),
              onTap: () => Navigator.pop(context, _MenuChoice.export),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () => Navigator.pop(context, _MenuChoice.delete),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    switch (choice) {
      case _MenuChoice.rename:
        await rename(context, ref, conversation);
      case _MenuChoice.export:
        await BackupActionsUi.exportConversation(
          context,
          ref,
          conversation.id,
          copy: false,
        );
      case _MenuChoice.delete:
        await delete(
          context,
          ref,
          conversation,
          openConversationId: openConversationId,
        );
    }
  }
}

enum _MenuChoice { rename, export, delete }

class RenameDialog extends StatefulWidget {
  const RenameDialog({super.key, required this.initial});

  final String initial;

  @override
  State<RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<RenameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial)
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: widget.initial.length,
        );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Rename chat'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 96,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(hintText: 'Chat title'),
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Save')),
    ],
  );
}

/// Snackbar helper used by error paths.
void showFailureSnack(BuildContext context, Result<Object?> result) {
  if (result case Err(:final failure)) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(failure.description)));
  }
}
