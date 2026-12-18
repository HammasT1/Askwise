import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../../../core/error/result.dart';
import '../../../core/utils/clipboard_helper.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/backup_providers.dart';

/// UI flows for exporting and restoring chats. The work happens in the
/// backup use cases; these only move files and show feedback.
abstract final class BackupActionsUi {
  static void _snack(ScaffoldMessengerState messenger, String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  static String _plural(int n, String word) => '$n $word${n == 1 ? '' : 's'}';

  /// Copies the conversation as Markdown, or saves it as a `.md` file.
  static Future<void> exportConversation(
    BuildContext context,
    WidgetRef ref,
    String conversationId, {
    required bool copy,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(exportConversationMarkdownUseCaseProvider)(
      conversationId,
    );
    if (!context.mounted) return;
    switch (result) {
      case Err(:final failure):
        _snack(messenger, failure.description);
      case Ok(value: (fileName: _, :final content)) when copy:
        await ClipboardHelper.copy(
          context,
          content,
          confirmation: 'Chat copied as Markdown',
        );
      case Ok(value: (:final fileName, :final content)):
        await _save(
          messenger,
          ref,
          fileName: fileName,
          content: content,
          mimeType: 'text/markdown',
          success: 'Chat exported',
        );
    }
  }

  /// Saves every conversation to a JSON backup file.
  static Future<void> exportBackup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(exportBackupUseCaseProvider)();
    switch (result) {
      case Err(:final failure):
        _snack(messenger, failure.description);
      case Ok(value: (:final fileName, :final content)):
        await _save(
          messenger,
          ref,
          fileName: fileName,
          content: content,
          mimeType: 'application/json',
          success: 'Backup saved',
        );
    }
  }

  /// Picks a backup file and adds its chats to this device.
  static Future<void> restoreBackup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final String source;
    try {
      final bytes = await ref
          .read(fileServiceProvider)
          .open(extensions: const ['json']);
      if (bytes == null) return;
      source = utf8.decode(bytes);
    } on FormatException {
      _snack(messenger, 'This file is not a valid Askwise backup');
      return;
    } catch (_) {
      _snack(messenger, 'Could not open the file');
      return;
    }
    final result = await ref.read(importBackupUseCaseProvider)(source);
    switch (result) {
      case Err(:final failure):
        _snack(messenger, failure.description);
      case Ok(value: (:final conversations, :final messages)):
        _snack(
          messenger,
          'Restored ${_plural(conversations, 'chat')} '
          '(${_plural(messages, 'message')})',
        );
    }
  }

  static Future<void> _save(
    ScaffoldMessengerState messenger,
    WidgetRef ref, {
    required String fileName,
    required String content,
    required String mimeType,
    required String success,
  }) async {
    try {
      final saved = await ref
          .read(fileServiceProvider)
          .save(
            fileName: fileName,
            bytes: utf8.encode(content),
            mimeType: mimeType,
          );
      if (saved) _snack(messenger, success);
    } catch (_) {
      _snack(messenger, 'Could not save the file');
    }
  }
}
