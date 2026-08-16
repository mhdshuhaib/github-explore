import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';
import '../constants/app_strings.dart';
import '../errors/app_exception.dart';
import 'fade_slide_in.dart';

/// The shared layout for every non-content state: idle, empty and error.
///
/// One widget for all three keeps the visual language consistent and means a
/// new screen gets well-designed states for free.
class StatusView extends StatelessWidget {
  const StatusView({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
    this.retryLabel = AppStrings.retry,
    this.tone = StatusTone.neutral,
    super.key,
  });

  /// Builds the appropriate presentation for a domain failure.
  ///
  /// The icon and tone are derived from the exception type, so the user gets a
  /// recognisable signal — and the retry button only appears for failures
  /// where retrying can actually help.
  factory StatusView.fromException(
    AppException exception, {
    VoidCallback? onRetry,
    Key? key,
  }) {
    final IconData icon = switch (exception) {
      NetworkException() => Icons.wifi_off_rounded,
      TimeoutException() => Icons.schedule_rounded,
      NotFoundException() => Icons.person_search_rounded,
      RateLimitException() => Icons.hourglass_top_rounded,
      ServerException() => Icons.cloud_off_rounded,
      ParsingException() => Icons.report_gmailerrorred_rounded,
      StorageException() => Icons.sd_card_alert_rounded,
      UnknownException() => Icons.error_outline_rounded,
    };

    return StatusView(
      key: key,
      icon: icon,
      title: exception.title,
      message: exception.message,
      tone: exception is RateLimitException
          ? StatusTone.warning
          : StatusTone.error,
      onRetry: exception.isRetryable ? onRetry : null,
    );
  }

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final Color accent = switch (tone) {
      StatusTone.neutral => scheme.primary,
      StatusTone.warning => scheme.tertiary,
      StatusTone.error => scheme.error,
    };

    return FadeSlideIn(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // The icon is decorative — the title and message carry the
              // meaning, so state is never communicated by colour alone.
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: accent),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                title,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              if (onRetry != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                FilledButton.tonalIcon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(retryLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum StatusTone { neutral, warning, error }
