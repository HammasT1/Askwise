import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/theme/chat_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/staggered_entrance.dart';
import '../../domain/entities/chat_message.dart';
import '../../../../core/widgets/brand_mark.dart';
import 'message_bubble.dart';
import 'streaming_indicators.dart';

typedef MessageActionsBuilder = MessageActions Function(ChatMessage message);

/// Scrollable conversation with sticky day headers and auto-scroll.
///
/// Auto-scroll follows new content while the user is at the bottom, pauses
/// as soon as they scroll up, and resumes when they return to the bottom
/// (or tap "jump to latest").
class MessageList extends StatefulWidget {
  const MessageList({
    super.key,
    required this.messages,
    required this.actionsFor,
    this.topInset = 0,
    this.bottomInset = 0,
    this.showPendingReply = false,
  });

  /// Shows a typing bubble after the last message while a reply is being
  /// set up but hasn't produced its first snapshot yet.
  final bool showPendingReply;

  final List<ChatMessage> messages;
  final MessageActionsBuilder actionsFor;

  /// Space covered by the app bar; the viewport starts below it but paints
  /// above it so content scrolls under the glass.
  final double topInset;

  /// Space covered by the composer.
  final double bottomInset;

  @override
  State<MessageList> createState() => MessageListState();
}

class MessageListState extends State<MessageList> {
  final ScrollController _controller = ScrollController();
  bool _followBottom = true;
  bool _showJump = false;

  /// Messages present at first build or already animated in.
  final Set<String> _seen = {};

  static const double _bottomSlack = 80;

  @override
  void initState() {
    super.initState();
    _seen.addAll(widget.messages.map((m) => m.id));
    _scheduleScrollToBottom(animate: false, settle: true);
  }

  @override
  void didUpdateWidget(MessageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.messages;
    final now = widget.messages;
    final added = now.length != old.length;
    final pendingChanged =
        widget.showPendingReply != oldWidget.showPendingReply;
    final grew =
        now.isNotEmpty &&
        old.isNotEmpty &&
        now.last.id == old.last.id &&
        now.last.content.length != old.last.content.length;

    // Sending a message always brings the user back to the bottom.
    if (added && now.isNotEmpty && now.last.isUser) _followBottom = true;

    if ((added ||
            grew ||
            pendingChanged ||
            widget.bottomInset != oldWidget.bottomInset) &&
        _followBottom) {
      _scheduleScrollToBottom(animate: added);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _atBottom {
    if (!_controller.hasClients) return true;
    final p = _controller.position;
    return p.maxScrollExtent - p.pixels <= _bottomSlack;
  }

  void _scheduleScrollToBottom({required bool animate, bool settle = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final target = _controller.position.maxScrollExtent;
      if (animate && !reduceMotion(context)) {
        _controller.animateTo(
          target,
          duration: Durations2.medium,
          curve: Curves2.emphasized,
        );
      } else {
        _controller.jumpTo(target);
      }
      // Lazy slivers estimate extents; a second pass lands exactly.
      if (settle) _scheduleScrollToBottom(animate: false);
    });
  }

  /// Scrolls to the newest message and resumes following.
  void jumpToLatest() {
    setState(() {
      _followBottom = true;
      _showJump = false;
    });
    _scheduleScrollToBottom(animate: true);
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0) return false;
    final atBottom = _atBottom;
    if (n is UserScrollNotification) {
      // Scrolling toward older messages pauses auto-scroll.
      if (n.direction == ScrollDirection.forward && !atBottom) {
        _followBottom = false;
      }
    } else if (n is ScrollUpdateNotification && n.dragDetails != null) {
      if (!atBottom) _followBottom = false;
    }
    if (atBottom) _followBottom = true;

    final show = !atBottom;
    if (show != _showJump) setState(() => _showJump = show);
    return false;
  }

  List<(DateTime, List<ChatMessage>)> _groupByDay() {
    final groups = <(DateTime, List<ChatMessage>)>[];
    for (final m in widget.messages) {
      final local = m.createdAt.toLocal();
      if (groups.isEmpty || !DateLabels.isSameDay(groups.last.$1, local)) {
        groups.add((local, [m]));
      } else {
        groups.last.$2.add(m);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final groups = _groupByDay();
    final headerExtent = MediaQuery.textScalerOf(context).scale(14) + 30;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(top: widget.topInset),
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: CustomScrollView(
              key: const PageStorageKey('message-list'),
              controller: _controller,
              // Paint outside the viewport so messages slide under the
              // glass app bar while pinned headers stay below it.
              clipBehavior: Clip.none,
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: Spacing.xs)),
                for (final (day, messages) in groups)
                  SliverMainAxisGroup(
                    slivers: [
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _DayHeader(
                          label: DateLabels.dayHeader(day),
                          extent: headerExtent,
                        ),
                      ),
                      SliverList.builder(
                        itemCount: messages.length,
                        itemBuilder: (context, i) => _item(messages[i]),
                      ),
                    ],
                  ),
                if (widget.showPendingReply)
                  const SliverToBoxAdapter(child: _PendingReply()),
                SliverToBoxAdapter(
                  child: SizedBox(height: widget.bottomInset + Spacing.md),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: widget.bottomInset + Spacing.sm,
          child: Center(
            child: AnimatedScale(
              scale: _showJump ? 1 : 0,
              duration: Durations2.medium,
              curve: _showJump ? Curves2.spring : Curves2.emphasized,
              child: _JumpButton(onPressed: _showJump ? jumpToLatest : null),
            ),
          ),
        ),
      ],
    );
  }

  Widget _item(ChatMessage message) {
    final isNew = _seen.add(message.id);
    return Center(
      key: ValueKey(message.id),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.maxChatContentWidth,
        ),
        child: StaggeredEntrance(
          index: 0,
          animate: isNew,
          child: MessageBubble(
            message: message,
            actions: widget.actionsFor(message),
          ),
        ),
      ),
    );
  }
}

class _JumpButton extends StatelessWidget {
  const _JumpButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
      elevation: 3,
      shadowColor: Colors.black26,
      child: IconButton(
        key: const ValueKey('jump-to-latest'),
        tooltip: 'Jump to latest message',
        onPressed: onPressed,
        icon: const Icon(Icons.arrow_downward_rounded),
      ),
    );
  }
}

class _DayHeader extends SliverPersistentHeaderDelegate {
  const _DayHeader({required this.label, required this.extent});

  final String label;
  final double extent;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final theme = Theme.of(context);
    final chat = ChatColors.of(context);
    return Center(
      child: Semantics(
        header: true,
        child: AnimatedContainer(
          duration: Durations2.fast,
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.sm,
            vertical: Spacing.xxs,
          ),
          decoration: BoxDecoration(
            color: overlaps
                ? theme.colorScheme.surface.withValues(alpha: 0.92)
                : theme.colorScheme.surfaceContainerLow,
            borderRadius: Radii.pillAll,
            border: Border.all(color: chat.assistantBubbleBorder),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: chat.timestamp),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_DayHeader oldDelegate) =>
      label != oldDelegate.label || extent != oldDelegate.extent;
}

class _PendingReply extends StatelessWidget {
  const _PendingReply();

  @override
  Widget build(BuildContext context) {
    final chat = ChatColors.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.maxChatContentWidth,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.xs,
          ),
          child: Row(
            children: [
              const ExcludeSemantics(child: BrandMark(size: 30)),
              const SizedBox(width: Spacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.md,
                  vertical: Spacing.sm,
                ),
                decoration: BoxDecoration(
                  color: chat.assistantBubble,
                  border: Border.all(color: chat.assistantBubbleBorder),
                  borderRadius: Radii.lgAll,
                ),
                child: const TypingIndicator(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
