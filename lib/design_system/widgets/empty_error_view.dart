import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Reusable empty, error, and offline state view styled for the Slate palette.
class EmptyErrorView extends StatelessWidget {
  const EmptyErrorView({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.isError = false,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  /// Preset for empty lists/searches (neutral Slate styling).
  const EmptyErrorView.empty({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  }) : isError = false;

  /// Preset for recoverable network/validation errors (subtle Red styling).
  const EmptyErrorView.error({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.error_outline_rounded,
    this.actionLabel = 'Coba Lagi',
    this.onAction,
    this.compact = false,
  }) : isError = true;

  /// Preset for full-screen offline states with no cached fallback.
  const EmptyErrorView.offline({
    super.key,
    this.title = 'Tidak Ada Koneksi Internet',
    this.message =
        'Periksa koneksi Wi-Fi atau data seluler Anda lalu coba muat ulang.',
    this.icon = Icons.wifi_off_rounded,
    this.actionLabel = 'Muat Ulang',
    this.onAction,
    this.compact = false,
  }) : isError = false;

  final String title;
  final String? message;
  final IconData icon;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final iconBg = isError ? AppColors.errorBg : AppColors.slate100;
    final iconBorder = isError ? AppColors.errorBorder : AppColors.border;
    final iconColor = isError ? AppColors.error : AppColors.slate500;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xl),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isError ? AppColors.errorBorder : AppColors.border,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: compact ? 44 : 56,
                height: compact ? 44 : 56,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: iconBorder, width: 1),
                ),
                child: Icon(
                  icon,
                  size: compact ? 22 : 28,
                  color: iconColor,
                ),
              ),
              SizedBox(height: compact ? AppSpacing.md : AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: compact ? textTheme.titleMedium : textTheme.titleLarge,
              ),
              if (message != null && message!.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: compact ? AppSpacing.md : AppSpacing.lg),
                SizedBox(
                  width: compact ? null : double.infinity,
                  child: isError
                      ? ElevatedButton.icon(
                          onPressed: onAction,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(actionLabel!),
                        )
                      : OutlinedButton(
                          onPressed: onAction,
                          child: Text(actionLabel!),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact amber banner indicating offline mode while cached data is displayed.
class OfflineStatusBanner extends StatelessWidget {
  const OfflineStatusBanner({
    super.key,
    this.message = 'Mode Offline — Menampilkan data menu tersimpan',
    this.onRetry,
    this.retryLabel = 'Coba Lagi',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.offlineBg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.offlineBorder, width: 1),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: AppColors.offlineText,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                height: 1.35,
                color: AppColors.offlineText,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: AppSpacing.sm),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.offlineText,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                retryLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
