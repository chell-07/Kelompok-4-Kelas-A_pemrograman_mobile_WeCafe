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

/// Smart screen wrapping Member 1's [CustomerOrderHistoryPreview] at `/orders/history`.
class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({
    super.key,
    this.tableNumber,
  });

  final int? tableNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(orderHistoryProvider);
    final activeTable =
        tableNumber ?? ref.watch(tableControllerProvider).tableNumber;
    final isOffline = switch (ref.watch(cafeInfoOfflineProvider)) {
      AsyncData(:final value) => value,
      _ => false,
    };

    final backRoute =
        activeTable != null ? '/?table=$activeTable' : '/';

    return WeCafeBackScope(
      fallbackRoute: backRoute,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: switch (historyAsync) {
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
                    badgeMode: WeCafeHeaderBadgeMode.table,
                    tableNumber: activeTable,
                    onTapBadge: () => context.push('/scan'),
                    onBack: () => navigateBackOrFallback(
                      context,
                      fallbackRoute: backRoute,
                    ),
                  ),
                ),
                const Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: OrderListSkeleton(),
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
                    badgeMode: WeCafeHeaderBadgeMode.table,
                    tableNumber: activeTable,
                    onTapBadge: () => context.push('/scan'),
                    onBack: () => navigateBackOrFallback(
                      context,
                      fallbackRoute: backRoute,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: EmptyErrorView.error(
                      title: 'Gagal Memuat Riwayat Pesanan',
                      message:
                          'Periksa koneksi internet Anda lalu coba muat ulang.',
                      onAction: () => ref.invalidate(orderHistoryProvider),
                    ),
                  ),
                ),
              ],
            ),
            AsyncData(value: final orders) when orders.isEmpty => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    0,
                  ),
                  child: WeCafeHeader(
                    badgeMode: WeCafeHeaderBadgeMode.table,
                    tableNumber: activeTable,
                    onTapBadge: () => context.push('/scan'),
                    onBack: () => navigateBackOrFallback(
                      context,
                      fallbackRoute: backRoute,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: EmptyErrorView.empty(
                      title: 'Belum Ada Riwayat Pesanan',
                      message:
                          'Pesanan yang Anda kirim akan tampil di sini.',
                      icon: Icons.receipt_long_outlined,
                      actionLabel: 'Pesan Sekarang',
                      onAction: () => context.push(
                        activeTable != null
                            ? '/order?table=$activeTable'
                            : '/scan',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            AsyncData(value: final orders) => CustomerOrderHistoryPreview(
              tableNumber: activeTable,
              orders: orders
                  .map(
                    (order) =>
                        order.toPreviewOrder(tableNumberOverride: activeTable),
                  )
                  .toList(),
              isOffline: isOffline,
              onTapTableBadge: () => context.push('/scan'),
              onBack: () => navigateBackOrFallback(
                context,
                fallbackRoute: backRoute,
              ),
              onSelectOrder: (orderId) =>
                  context.push('/order-status/$orderId'),
              onRetryOffline: () {
                ref.invalidate(cafeInfoOfflineProvider);
                ref.invalidate(orderHistoryProvider);
              },
            ),
          },
        ),
      ),
    );
  }
}
