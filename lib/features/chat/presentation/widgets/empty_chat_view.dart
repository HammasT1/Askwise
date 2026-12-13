import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/staggered_entrance.dart';

/// Greeting and suggestion cards for a new conversation.
class EmptyChatView extends StatelessWidget {
  const EmptyChatView({
    super.key,
    required this.onSuggestion,
    this.enabled = true,
  });

  final ValueChanged<String> onSuggestion;
  final bool enabled;

  static const List<(IconData, String, String)> suggestions = [
    (
      Icons.lightbulb_outline_rounded,
      'Explain',
      'Explain how vaccines train the immune system',
    ),
    (Icons.code_rounded, 'Code', 'Write a Dart function that debounces calls'),
    (
      Icons.compare_arrows_rounded,
      'Compare',
      'Compare SQL vs NoSQL databases in a table',
    ),
    (
      Icons.checklist_rounded,
      'Plan',
      'Give me a step-by-step plan to learn Flutter',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StaggeredEntrance(index: 0, child: BrandMark(size: 64)),
              const SizedBox(height: Spacing.lg),
              StaggeredEntrance(
                index: 1,
                child: Text(
                  'How can I help today?',
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: Spacing.xs),
              StaggeredEntrance(
                index: 2,
                child: Text(
                  'Ask a question, or start with one of these.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: Spacing.xl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 480 ? 2 : 1;
                  final width =
                      (constraints.maxWidth - Spacing.sm * (columns - 1)) /
                      columns;
                  return Wrap(
                    spacing: Spacing.sm,
                    runSpacing: Spacing.sm,
                    children: [
                      for (final (i, (icon, label, prompt))
                          in suggestions.indexed)
                        SizedBox(
                          width: width,
                          child: StaggeredEntrance(
                            index: 3 + i,
                            child: _SuggestionCard(
                              icon: icon,
                              label: label,
                              prompt: prompt,
                              onTap: enabled
                                  ? () => onSuggestion(prompt)
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.icon,
    required this.label,
    required this.prompt,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String prompt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PressableScale(
      scale: 0.97,
      enabled: onTap != null,
      child: Material(
        color: scheme.surface.withValues(alpha: 0.75),
        shape: RoundedRectangleBorder(
          borderRadius: Radii.lgAll,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            // Room for two lines of prompt, scaled with the text size.
            constraints: BoxConstraints(
              minHeight: MediaQuery.textScalerOf(context).scale(40) + 34,
            ),
            padding: const EdgeInsets.all(Spacing.md),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.10),
                    borderRadius: Radii.smAll,
                  ),
                  child: Icon(icon, size: 20, color: scheme.primary),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: theme.textTheme.labelLarge),
                      const SizedBox(height: 2),
                      Text(
                        prompt,
                        style: theme.textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
