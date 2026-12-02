import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/core/models/preview_mappers.dart';
import 'package:wecafe/core/router/app_navigation.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/design_system/preview/shared_preview_widgets.dart';
import 'package:wecafe/design_system/widgets/empty_error_view.dart';
import 'package:wecafe/design_system/widgets/loading_skeleton.dart';
import 'package:wecafe/features/cafe_info/presentation/providers/cafe_info_providers.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';
import 'package:wecafe/features/checkout/presentation/controllers/order_tracker_controller.dart';

/// Smart screen wrapping Member 1's [CustomerOrderStatusPreview] at `/order-status/:id`.
class OrderStatusScreen extends ConsumerWidget {
  const OrderStatusScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderTrackerProvider(orderId));
    final activeTable = ref.watch(tableControllerProvider).tableNumber;
    final isOffline = switch (ref.watch(cafeInfoOfflineProvider)) {
      AsyncData(:final value) => value,
      _ => false,
    };

    final activeOrderTable = switch (orderAsync) {
      AsyncData(value: final order?) => order.tableId ?? activeTable,
      _ => activeTable,
    };
    final fallbackRoute =
        activeOrderTable != null && activeOrderTable > 0
        ? '/?table=$activeOrderTable'
        : '/';

    return WeCafeBackScope(
      fallbackRoute: fallbackRoute,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              WeCafeBackBar(fallbackRoute: fallbackRoute),
              Expanded(
                child: switch (orderAsync) {
                  AsyncLoading() => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.xs,
                          AppSpacing.lg,
                          0,
                        ),
                        child: WeCafeHeader(
                          badgeMode: activeTable != null
                              ? WeCafeHeaderBadgeMode.table
                              : WeCafeHeaderBadgeMode.none,
                          tableNumber: activeTable,
                          onTapBadge: () => context.push('/scan'),
                        ),
                      ),
                      const Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: OrderCardSkeleton(),
                        ),
                      ),
                    ],
                  ),
                  AsyncError() => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.xs,
                          AppSpacing.lg,
                          0,
                        ),
                        child: WeCafeHeader(
                          badgeMode: activeTable != null
                              ? WeCafeHeaderBadgeMode.table
                              : WeCafeHeaderBadgeMode.none,
                          tableNumber: activeTable,
                          onTapBadge: () => context.push('/scan'),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: EmptyErrorView.error(
                            title: 'Gagal Memuat Status Pesanan',
                            message:
                                'Terjadi kendala saat melacak pesanan #$orderId.',
                            onAction: () =>
                                ref.invalidate(orderTrackerProvider(orderId)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  AsyncData(value: null) => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.xs,
                          AppSpacing.lg,
                          0,
                        ),
                        child: WeCafeHeader(
                          badgeMode: activeTable != null
                              ? WeCafeHeaderBadgeMode.table
                              : WeCafeHeaderBadgeMode.none,
                          tableNumber: activeTable,
                          onTapBadge: () => context.push('/scan'),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: EmptyErrorView.empty(
                            title: 'Pesanan Tidak Ditemukan',
                            message:
                                'Pesanan #$orderId tidak tersedia atau belum disinkronkan.',
                            icon: Icons.receipt_long_outlined,
                            actionLabel: 'Lihat Riwayat',
                            onAction: () => context.push('/orders/history'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  AsyncData(value: final order?) => CustomerOrderStatusPreview(
                    order: order.toPreviewOrder(tableNumberOverride: activeTable),
                    isOffline: isOffline,
                    onTapTableBadge: () => context.push('/scan'),
                    onOrderMore: () {
                      final targetTable = order.tableId ?? activeTable;
                      context.push(
                        targetTable != null && targetTable > 0
                            ? '/order?table=$targetTable'
                            : '/scan',
                      );
                    },
                    onViewHistory: () => context.push('/orders/history'),
                    onRetryOffline: () {
                      ref.invalidate(cafeInfoOfflineProvider);
                      ref.invalidate(orderTrackerProvider(orderId));
                    },
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
