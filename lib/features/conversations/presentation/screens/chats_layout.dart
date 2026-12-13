import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/routing/app_shell.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/ids.dart';
import '../../../../core/widgets/ambient_background.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/gradient_button.dart';
import 'conversations_pane.dart';

/// Single column on phones; list + detail panes on tablets and desktop.
class ChatsLayout extends StatelessWidget {
  const ChatsLayout({super.key, required this.child, this.selectedId});

  final Widget child;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    if (!isTwoPane(context)) return child;
    return Row(
      children: [
        SizedBox(
          width: AppConstants.listPaneWidth,
          // The list lives outside the detail navigator, so heroes would
          // have no matching route; disable them here.
          child: HeroMode(
            enabled: false,
            child: ConversationsPane(selectedId: selectedId),
          ),
        ),
        VerticalDivider(
          width: 1,
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// `/chats`: the list on phones, a welcome placeholder on wide layouts.
class ChatsIndexPage extends StatelessWidget {
  const ChatsIndexPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!isTwoPane(context)) return const ConversationsPane();
    final theme = Theme.of(context);
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: AmbientBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 72),
                const SizedBox(height: Spacing.lg),
                Text(
                  'Pick a chat or start fresh',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Spacing.xs),
                Text(
                  AppConstants.appTagline,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Spacing.lg),
                GradientButton(
                  onPressed: () => context.go(Routes.chat(generateId())),
                  icon: Icons.add_rounded,
                  label: 'New chat',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
