import 'package:flutter/material.dart';

import '../error/failure.dart';
import '../theme/tokens.dart';

/// Centered illustration + title + body + optional action.
///
/// TODO(assets): pass an illustration from `AppAssets` via [illustration];
/// until then a tinted icon badge is drawn.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.illustration,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              illustration ??
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 32, color: scheme.primary),
                  ),
              const SizedBox(height: Spacing.lg),
              Text(
                title,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: Spacing.xs),
                Text(
                  message!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: Spacing.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// User-facing copy for a [Failure].
extension FailurePresentation on Failure {
  IconData get icon => switch (this) {
    NetworkFailure() => Icons.wifi_off_rounded,
    UnauthorizedFailure() => Icons.key_off_rounded,
    RateLimitFailure() => Icons.hourglass_top_rounded,
    ServerFailure() => Icons.cloud_off_rounded,
    StorageFailure() => Icons.sd_card_alert_outlined,
    _ => Icons.error_outline_rounded,
  };

  String get title => switch (this) {
    NetworkFailure() => 'You\'re offline',
    UnauthorizedFailure() => 'API key problem',
    RateLimitFailure() => 'Slow down a little',
    ServerFailure() => 'The AI service had a problem',
    StorageFailure() => 'Couldn\'t save locally',
    CancelledFailure() => 'Stopped',
    ValidationFailure() => 'Check your input',
    UnknownFailure() => 'Something went wrong',
  };

  String get description => switch (this) {
    NetworkFailure() => 'Check your connection and try again.',
    UnauthorizedFailure() =>
      'Your API key is missing or was rejected. Update it in Settings.',
    RateLimitFailure(:final retryAfter) =>
      retryAfter == null
          ? 'Too many requests. Wait a moment, then retry.'
          : 'Too many requests. Try again in ${retryAfter.inSeconds}s.',
    ServerFailure() =>
      'The provider returned an error. Retrying usually helps.',
    StorageFailure() => 'Your device storage reported an error.',
    CancelledFailure() => 'The request was cancelled.',
    ValidationFailure(:final message) => message,
    UnknownFailure() => 'An unexpected error occurred. Please try again.',
  };
}

/// Full-area error with retry.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.failure, this.onRetry});

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: failure.icon,
    title: failure.title,
    message: failure.description,
    action: onRetry == null
        ? null
        : FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
  );
}
