import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/conversations/presentation/screens/chats_layout.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/settings/presentation/controllers/settings_controller.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import 'app_shell.dart';
import 'routes.dart';
import 'transitions.dart';

part 'app_router.g.dart';

final GlobalKey<NavigatorState> _rootKey = GlobalKey(debugLabel: 'root');

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Re-run redirects when onboarding completes or is reset.
  final refresh = ValueNotifier<bool>(
    ref.read(settingsControllerProvider).onboardingComplete,
  );
  ref.listen(
    settingsControllerProvider.select((s) => s.onboardingComplete),
    (_, done) => refresh.value = done,
  );

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.chats,
    refreshListenable: refresh,
    redirect: (context, state) {
      final onboarded = refresh.value;
      final atOnboarding = state.matchedLocation == Routes.onboarding;
      if (!onboarded && !atOnboarding) return Routes.onboarding;
      if (onboarded && atOnboarding) return Routes.chats;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.onboarding,
        pageBuilder: (context, state) => fadeThroughPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
        ),
      ),
      StatefulShellRoute(
        builder: (context, state, shell) =>
            AppShell(shell: shell, location: state.uri),
        navigatorContainerBuilder: (context, shell, children) =>
            FadeThroughBranches(
              currentIndex: shell.currentIndex,
              children: children,
            ),
        branches: [
          StatefulShellBranch(
            routes: [
              ShellRoute(
                builder: (context, state, child) => ChatsLayout(
                  selectedId: Routes.chatIdOf(state.uri),
                  child: child,
                ),
                routes: [
                  GoRoute(
                    path: Routes.chats,
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: const ChatsIndexPage(),
                    ),
                    routes: [
                      GoRoute(
                        path: ':id',
                        pageBuilder: (context, state) {
                          final id = state.pathParameters['id']!;
                          final page = ChatScreen(
                            key: ValueKey(id),
                            conversationId: id,
                          );
                          return isTwoPane(context)
                              ? fadeThroughPage(key: state.pageKey, child: page)
                              : sharedAxisPage(key: state.pageKey, child: page);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const SettingsScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}
