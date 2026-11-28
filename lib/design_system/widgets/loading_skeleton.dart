import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Minimalist pulsing skeleton placeholder using the Slate neutral scale.
class LoadingSkeleton extends StatefulWidget {
  const LoadingSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double height;
  final BorderRadius? borderRadius;
  final BoxShape shape;

  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: AppColors.slate100,
      end: AppColors.slate200,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: _colorAnimation.value ?? AppColors.slate100,
            shape: widget.shape,
            borderRadius: widget.shape == BoxShape.circle
                ? null
                : (widget.borderRadius ?? BorderRadius.circular(AppRadius.sm)),
          ),
        );
      },
    );
  }
}

/// Skeleton card mirroring the structure of a menu item card
/// (thumbnail, category pill, item title, and price).
class MenuCardSkeleton extends StatelessWidget {
  const MenuCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LoadingSkeleton(
            width: double.infinity,
            height: 112,
            borderRadius: BorderRadius.zero,
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LoadingSkeleton(
                  width: 56,
                  height: 14,
                  borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
                ),
                SizedBox(height: AppSpacing.sm),
                LoadingSkeleton(width: double.infinity, height: 16),
                SizedBox(height: 6),
                LoadingSkeleton(width: 84, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Non-scrollable 2-column grid of [MenuCardSkeleton] items for loading states.
class MenuGridSkeleton extends StatelessWidget {
  const MenuGridSkeleton({
    super.key,
    this.itemCount = 6,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        mainAxisExtent: 204,
      ),
      itemBuilder: (context, index) => const MenuCardSkeleton(),
    );
  }
}

/// Skeleton card mirroring an order status or order history row.
class OrderCardSkeleton extends StatelessWidget {
  const OrderCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LoadingSkeleton(width: 110, height: 18),
              LoadingSkeleton(
                width: 88,
                height: 26,
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          LoadingSkeleton(width: 160, height: 13),
          SizedBox(height: AppSpacing.md),
          Divider(height: 1),
          SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              LoadingSkeleton(width: 72, height: 14),
              LoadingSkeleton(width: 96, height: 16),
            ],
          ),
        ],
      ),
    );
  }
}

/// Non-scrollable list of [OrderCardSkeleton] items for order loading states.
class OrderListSkeleton extends StatelessWidget {
  const OrderListSkeleton({
    super.key,
    this.itemCount = 4,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, _) => const OrderCardSkeleton(),
    );
  }
}
