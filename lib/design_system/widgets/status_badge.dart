import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Visual specification resolved for a given order status string.
@immutable
class OrderStatusVisual {
  const OrderStatusVisual({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.borderColor,
    required this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;
  final IconData icon;
}

/// Pill badge displaying one of the 4 OZEIS Cafe order statuses:
/// `pending` (Orange), `preparing` (Blue), `served` (Indigo), and `paid` (Green).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.label,
    this.showIcon = true,
    this.compact = false,
  });

  /// Raw status string (`pending`, `preparing`, `served`, `paid`).
  final String status;

  /// Optional override text shown instead of the default localized label.
  final String? label;

  /// Whether to show the status icon next to the label.
  final bool showIcon;

  /// Reduces padding and typography size for dense cards or list items.
  final bool compact;

  /// Resolves visual tokens for [status] case-insensitively.
  static OrderStatusVisual resolve(String status) {
    switch (status.trim().toLowerCase()) {
      case 'pending':
        return const OrderStatusVisual(
          label: 'Menunggu',
          backgroundColor: AppColors.statusPendingBg,
          foregroundColor: AppColors.statusPendingText,
          borderColor: AppColors.statusPendingBorder,
          icon: Icons.schedule_rounded,
        );
      case 'preparing':
        return const OrderStatusVisual(
          label: 'Diproses',
          backgroundColor: AppColors.statusPreparingBg,
          foregroundColor: AppColors.statusPreparingText,
          borderColor: AppColors.statusPreparingBorder,
          icon: Icons.local_cafe_rounded,
        );
      case 'served':
        return const OrderStatusVisual(
          label: 'Disajikan',
          backgroundColor: AppColors.statusServedBg,
          foregroundColor: AppColors.statusServedText,
          borderColor: AppColors.statusServedBorder,
          icon: Icons.room_service_rounded,
        );
      case 'paid':
        return const OrderStatusVisual(
          label: 'Selesai',
          backgroundColor: AppColors.statusPaidBg,
          foregroundColor: AppColors.statusPaidText,
          borderColor: AppColors.statusPaidBorder,
          icon: Icons.check_circle_rounded,
        );
      default:
        final trimmed = status.trim();
        return OrderStatusVisual(
          label: trimmed.isEmpty ? 'Unknown' : trimmed,
          backgroundColor: AppColors.slate100,
          foregroundColor: AppColors.slate700,
          borderColor: AppColors.slate200,
          icon: Icons.info_outline_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final visual = resolve(status);
    final effectiveLabel = label ?? visual.label;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: compact ? AppSpacing.xs : 6,
      ),
      decoration: BoxDecoration(
        color: visual.backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: visual.borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              visual.icon,
              size: compact ? 13 : 15,
              color: visual.foregroundColor,
            ),
            SizedBox(width: compact ? 4 : 6),
          ],
          Text(
            effectiveLabel,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
              height: 1.1,
              color: visual.foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
