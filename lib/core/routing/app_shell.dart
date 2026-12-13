import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/app_constants.dart';
import '../theme/tokens.dart';
import '../widgets/brand_mark.dart';
import '../widgets/glass_container.dart';
import 'routes.dart';

bool isTwoPane(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= AppConstants.twoPaneBreakpoint;

/// Top-level navigation: a glass bottom bar on phones, a navigation rail on
/// tablets/desktop. The bottom bar slides away inside a chat on phones.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, required this.location});

  final StatefulNavigationShell shell;
  final Uri location;

  static const _destinations = [
    (
      icon: Icons.chat_bubble_outline_rounded,
      selected: Icons.chat_bubble_rounded,
      label: 'Chats',
    ),
    (icon: Icons.tune_rounded, selected: Icons.tune_rounded, label: 'Settings'),
  ];

  void _go(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final wide = isTwoPane(context);
    final inChat = Routes.chatIdOf(location) != null;

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              child: NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _go,
                labelType: NavigationRailLabelType.all,
                groupAlignment: -0.85,
                // New chats start from the conversation list's header, so
                // the rail only carries the brand mark and destinations.
                leading: const Padding(
                  padding: EdgeInsets.symmetric(vertical: Spacing.sm),
                  child: BrandMark(size: 40),
                ),
                destinations: [
                  for (final d in _destinations)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selected),
                      label: Text(d.label),
                    ),
                ],
              ),
            ),
            VerticalDivider(
              width: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            Expanded(child: shell),
          ],
        ),
      );
    }

    final hideBar = inChat && shell.currentIndex == 0;
    return Scaffold(
      extendBody: true,
      body: shell,
      // Hidden inside a chat so the composer owns the bottom edge; the
      // chat page's shared-axis transition covers the change.
      bottomNavigationBar: hideBar
          ? null
          : GlassContainer(
              borderSides: const {AxisDirection.up},
              child: NavigationBar(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _go,
                destinations: [
                  for (final d in _destinations)
                    NavigationDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selected),
                      label: d.label,
                    ),
                ],
              ),
            ),
    );
  }
}
