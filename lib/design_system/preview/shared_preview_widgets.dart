import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../widgets/widgets.dart';
import 'preview_models.dart';

/// Badge mode shown on the top-left white circle in [WeCafeHeader].
enum WeCafeHeaderBadgeMode { none, table, admin, cashier, kitchen }

/// WeCafe cup emblem + wordmark matching `start and login.png`.
class WeCafeBrandMark extends StatelessWidget {
  const WeCafeBrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.local_cafe_rounded,
          size: compact ? 22 : 48,
          color: AppColors.rosePrimaryDark,
        ),
        SizedBox(height: compact ? 1 : 4),
        Text(
          'WeCafe',
          style: TextStyle(
            fontSize: compact ? 14.5 : 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.3,
            color: AppColors.rosePrimaryDark,
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: 2),
          const Text(
            'The Comfy Cafe',
            style: TextStyle(
              fontSize: 11.5,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
              color: AppColors.slate600,
            ),
          ),
        ],
      ],
    );
  }
}

/// Shared Figma header with left circular mode/table badge and centered WeCafe mark.
/// Supports [onLongPressLogo] to reveal hidden developer preview controls.
class WeCafeHeader extends StatelessWidget {
  const WeCafeHeader({
    super.key,
    this.badgeMode = WeCafeHeaderBadgeMode.table,
    this.tableNumber,
    this.onTapBadge,
    this.onBack,
    this.onLongPressLogo,
    this.trailingActions = const <Widget>[],
  });

  final WeCafeHeaderBadgeMode badgeMode;
  final int? tableNumber;
  final VoidCallback? onTapBadge;
  final VoidCallback? onBack;
  final VoidCallback? onLongPressLogo;
  final List<Widget> trailingActions;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onBack != null)
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: AppColors.rosePrimaryDark,
                    ),
                    tooltip: 'Kembali',
                  ),
                if (badgeMode != WeCafeHeaderBadgeMode.none)
                  _HeaderCircleBadge(
                    badgeMode: badgeMode,
                    tableNumber: tableNumber,
                    onTap: onTapBadge,
                  ),
              ],
            ),
          ),
          GestureDetector(
            onLongPress: onLongPressLogo,
            child: const WeCafeBrandMark(compact: true),
          ),
          if (trailingActions.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: trailingActions,
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderCircleBadge extends StatelessWidget {
  const _HeaderCircleBadge({
    required this.badgeMode,
    required this.tableNumber,
    this.onTap,
  });

  final WeCafeHeaderBadgeMode badgeMode;
  final int? tableNumber;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        width: 58,
        height: 58,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.rosePrimary.withValues(alpha: 0.14),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(child: _buildBadgeContent()),
      ),
    );
  }

  Widget _buildBadgeContent() {
    switch (badgeMode) {
      case WeCafeHeaderBadgeMode.admin:
        return const Text(
          'ADMIN\nMODE',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9,
            height: 1.15,
            fontWeight: FontWeight.w900,
            color: AppColors.rosePrimaryDark,
          ),
        );
      case WeCafeHeaderBadgeMode.cashier:
        return const Text(
          'CASHIER\nMODE',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9,
            height: 1.15,
            fontWeight: FontWeight.w900,
            color: AppColors.rosePrimaryDark,
          ),
        );
      case WeCafeHeaderBadgeMode.kitchen:
        return const Text(
          'KITCHEN\nMODE',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9,
            height: 1.15,
            fontWeight: FontWeight.w900,
            color: AppColors.rosePrimaryDark,
          ),
        );
      case WeCafeHeaderBadgeMode.table:
        if (tableNumber != null) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Table\nNumber',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 7.5,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  color: AppColors.rosePrimaryDark,
                ),
              ),
              Text(
                tableNumber.toString().padLeft(2, '0'),
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  color: AppColors.cameraAlertRed,
                ),
              ),
            ],
          );
        }
        return const Text(
          "Haven't got\na table\nnumber\nyet?",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 7.5,
            height: 1.08,
            fontWeight: FontWeight.w700,
            color: AppColors.rosePrimaryDark,
          ),
        );
      case WeCafeHeaderBadgeMode.none:
        return const SizedBox.shrink();
    }
  }
}

/// Network photo container with smooth skeleton loading and pastel icon fallback.
class WeCafePhotoBox extends StatelessWidget {
  const WeCafePhotoBox({
    super.key,
    required this.imageUrl,
    required this.fallbackIcon,
    required this.fallbackBg,
    this.width,
    this.height,
    this.borderRadius,
    this.fallbackIconSize = 36,
  });

  final String imageUrl;
  final IconData fallbackIcon;
  final Color fallbackBg;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final double fallbackIconSize;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(14);

    return ClipRRect(
      borderRadius: radius,
      child: Container(
        width: width,
        height: height,
        color: fallbackBg,
        child: imageUrl.isEmpty
            ? _buildFallback()
            : Image.network(
                imageUrl,
                width: width,
                height: height,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const LoadingSkeleton(
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: BorderRadius.zero,
                  );
                },
                errorBuilder: (context, error, stackTrace) => _buildFallback(),
              ),
      ),
    );
  }

  Widget _buildFallback() {
    return Center(
      child: Icon(
        fallbackIcon,
        size: fallbackIconSize,
        color: AppColors.rosePrimaryDark.withValues(alpha: 0.78),
      ),
    );
  }
}

/// Interactive stylized Google Map card pinned to Kampus Teknik Unhas (Gowa).
class TeknikUnhasMapCard extends StatelessWidget {
  const TeknikUnhasMapCard({super.key, required this.onOpenMaps});

  final VoidCallback onOpenMaps;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpenMaps,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 158,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFEDF2EB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _UnhasVectorMapPainter()),
            ),
            // Pin at Kampus Teknik Unhas
            Align(
              alignment: const Alignment(0.08, -0.18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.14),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Text(
                      'WeCafe • Teknik Unhas',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.rosePrimaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Icon(
                    Icons.location_on_rounded,
                    size: 32,
                    color: AppColors.cameraAlertRed,
                  ),
                ],
              ),
            ),
            // Bottom floating Google Maps location strip
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.map_rounded,
                      size: 18,
                      color: AppColors.linkBlue,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            PreviewCafeLocation.shortLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.slate800,
                            ),
                          ),
                          Text(
                            'Jl. Poros Malino KM. 6 • ${PreviewCafeLocation.coordinatesLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.linkBlue,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Text(
                        'Buka Maps',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnhasVectorMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF3F1EA);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Campus green zones
    final parkPaint = Paint()..color = const Color(0xFFD5EAD0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.06,
          size.height * 0.12,
          size.width * 0.28,
          size.height * 0.42,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.66,
          size.height * 0.14,
          size.width * 0.28,
          size.height * 0.36,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    // Campus building footprints
    final buildingPaint = Paint()..color = const Color(0xFFE3E5EA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.42,
          size.height * 0.18,
          size.width * 0.18,
          size.height * 0.22,
        ),
        const Radius.circular(6),
      ),
      buildingPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.16,
          size.height * 0.56,
          size.width * 0.20,
          size.height * 0.18,
        ),
        const Radius.circular(6),
      ),
      buildingPaint,
    );

    // Minor campus roads
    final minorRoad = Paint()
      ..color = AppColors.white
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final secondaryPath = Path()
      ..moveTo(size.width * 0.36, 0)
      ..lineTo(size.width * 0.38, size.height)
      ..moveTo(size.width * 0.62, 0)
      ..lineTo(size.width * 0.60, size.height * 0.68);
    canvas.drawPath(secondaryPath, minorRoad);

    // Main Jl. Poros Malino highway
    final highwayOutline = Paint()
      ..color = const Color(0xFFE6C57D)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final highwayFill = Paint()
      ..color = const Color(0xFFFFE59E)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final highwayPath = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.48,
        size.height * 0.50,
        size.width,
        size.height * 0.58,
      );
    canvas.drawPath(highwayPath, highwayOutline);
    canvas.drawPath(highwayPath, highwayFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full-width white title strip (`Menu`, `Your Order`, `Payment`) matching Figma.
class WeCafeSectionTitleBar extends StatelessWidget {
  const WeCafeSectionTitleBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: AppColors.rosePrimaryDark,
        ),
      ),
    );
  }
}

/// Bottom pill dock matching the soft coral-pink Figma action bars.
class WeCafeBottomPillBar extends StatelessWidget {
  const WeCafeBottomPillBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: child,
    );
  }
}

/// Viewfinder corner painter for QR scanner boxes.
class ViewfinderCornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.88)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 26.0;
    canvas.drawLine(Offset.zero, const Offset(len, 0), paint);
    canvas.drawLine(Offset.zero, const Offset(0, len), paint);

    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);

    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(
      Offset(0, size.height),
      Offset(0, size.height - len),
      paint,
    );

    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - len, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Shows the exact `NoTable Mode.png` #2 NOTIFICATION modal.
/// Returns `true` when the user taps `OK`.
Future<bool?> showWeCafeNoTableDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.25),
    builder: (dialogContext) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 320),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: 28,
              ),
              decoration: BoxDecoration(
                color: AppColors.rosePrimary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.rosePrimaryDark.withValues(alpha: 0.28),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'NOTIFICATION',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Please take a table before you order',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.white,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Shows the exact `HaveTable Bills and Pay.png` #2 payment method modal.
/// Returns `'Qris'` or `'Cash'`.
Future<String?> showWeCafePaymentMethodDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.25),
    builder: (dialogContext) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 320),
              padding: const EdgeInsets.fromLTRB(24, 18, 18, 28),
              decoration: BoxDecoration(
                color: AppColors.rosePrimary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.rosePrimaryDark.withValues(alpha: 0.28),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: InkWell(
                      onTap: () => Navigator.of(dialogContext).pop(),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.close_rounded,
                          color: AppColors.roseAccentText,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const Text(
                    'Choose Your Way To Pay',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _PaymentOptionPill(
                    label: 'Qris',
                    icon: Icons.qr_code_2_rounded,
                    onTap: () => Navigator.of(dialogContext).pop('Qris'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _PaymentOptionPill(
                    label: 'Cash',
                    icon: Icons.payments_outlined,
                    onTap: () => Navigator.of(dialogContext).pop('Cash'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _PaymentOptionPill extends StatelessWidget {
  const _PaymentOptionPill({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 18),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.white, size: 19),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
