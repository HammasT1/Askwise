import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/routing/app_shell.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../../core/utils/ids.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/staggered_entrance.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/conversation.dart';
import '../controllers/conversations_controller.dart';
import '../widgets/conversation_actions_ui.dart';
import '../widgets/conversation_tile.dart';

/// Searchable list of conversations. Used full-screen on phones and as the
/// left pane on wide layouts.
class ConversationsPane extends ConsumerStatefulWidget {
  const ConversationsPane({super.key, this.selectedId});

  final String? selectedId;

  @override
  ConsumerState<ConversationsPane> createState() => _ConversationsPaneState();
}

class _ConversationsPaneState extends ConsumerState<ConversationsPane> {
  late final TextEditingController _search;
  final Debouncer _debouncer = Debouncer(AppConstants.searchDebounce);

  /// Entrance animation runs once per screen, on the first loaded list.
  bool _entrancePlayed = false;

  /// Ids swiped away but not yet gone from the stream; hiding them avoids
  /// a frame where Dismissible is still in the tree.
  final Set<String> _hidden = {};

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: ref.read(conversationSearchProvider));
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() {}); // toggles the clear button
    _debouncer(() {
      if (mounted) ref.read(conversationSearchProvider.notifier).set(value);
    });
  }

  void _clearQuery() {
    _search.clear();
    _debouncer.cancel();
    ref.read(conversationSearchProvider.notifier).set('');
    setState(() {});
  }

  void _newChat() => context.go(Routes.chat(generateId()));

  void _delete(Conversation c) {
    setState(() => _hidden.add(c.id));
    ConversationActionsUi.delete(
      context,
      ref,
      c,
      openConversationId: widget.selectedId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final list = ref.watch(conversationListProvider);
    final query = ref.watch(conversationSearchProvider);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.lg,
                Spacing.md,
                Spacing.md,
                Spacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Chats',
                        style: theme.textTheme.headlineMedium,
                      ),
                    ),
                  ),
                  GradientButton(
                    onPressed: _newChat,
                    icon: Icons.add_rounded,
                    label: 'New',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.xs,
              ),
              child: TextField(
                controller: _search,
                onChanged: _onQueryChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search conversations',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: _clearQuery,
                        ),
                ),
              ),
            ),
            const SizedBox(height: Spacing.xs),
            Expanded(
              child: switch (list) {
                AsyncValue(:final value?) => _buildList(
                  value,
                  query,
                  bottomInset,
                ),
                AsyncValue(:final Failure error) => ErrorView(
                  failure: error,
                  onRetry: () => ref.invalidate(conversationListProvider),
                ),
                AsyncValue(error: != null) => ErrorView(
                  failure: const UnknownFailure(),
                  onRetry: () => ref.invalidate(conversationListProvider),
                ),
                _ => const _ListSkeleton(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<Conversation> all, String query, double bottomInset) {
    _hidden.removeWhere((id) => !all.any((c) => c.id == id));
    final items = [
      for (final c in all)
        if (!_hidden.contains(c.id)) c,
    ];

    if (items.isEmpty) {
      return query.isEmpty
          ? EmptyState(
              icon: Icons.forum_outlined,
              title: 'No conversations yet',
              message: 'Start a new chat and it will show up here.',
              // In two-pane mode the detail pane already offers this.
              action: isTwoPane(context)
                  ? null
                  : GradientButton(
                      onPressed: _newChat,
                      icon: Icons.add_rounded,
                      label: 'Start a chat',
                    ),
            )
          : EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No matches',
              message: 'Nothing found for “$query”.',
            );
    }

    final animate = !_entrancePlayed;
    if (animate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _entrancePlayed = true;
      });
    }

    return ListView.builder(
      padding: EdgeInsets.only(bottom: bottomInset + Spacing.md),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final c = items[index];
        return StaggeredEntrance(
          key: ValueKey(c.id),
          index: index,
          animate: animate,
          child: ConversationTile(
            conversation: c,
            selected: c.id == widget.selectedId,
            onTap: () => context.go(Routes.chat(c.id)),
            onRename: () => ConversationActionsUi.rename(context, ref, c),
            onDelete: () => _delete(c),
            onLongPress: () => ConversationActionsUi.showMenuSheet(
              context,
              ref,
              c,
              openConversationId: widget.selectedId,
            ),
          ),
        );
      },
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
    child: ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 8,
      itemBuilder: (_, _) => const ConversationTileSkeleton(),
    ),
  );
}
