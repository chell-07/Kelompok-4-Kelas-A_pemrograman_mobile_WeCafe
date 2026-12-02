import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/core/models/cart_item.dart';
import 'package:wecafe/core/models/preview_mappers.dart';
import 'package:wecafe/core/router/app_navigation.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/design_system/preview/shared_preview_widgets.dart';
import 'package:wecafe/design_system/widgets/empty_error_view.dart';
import 'package:wecafe/features/cafe_info/presentation/providers/cafe_info_providers.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';
import 'package:wecafe/features/checkout/presentation/controllers/cart_controller.dart';

/// Smart screen wrapping Member 1's [CartAndBillPreview] at `/cart`.
class CartSheetScreen extends ConsumerWidget {
  const CartSheetScreen({
    super.key,
    this.tableNumber,
  });

  final int? tableNumber;

  Future<void> _handlePayNow(
    BuildContext context,
    WidgetRef ref,
    CartState cartState,
  ) async {
    if (cartState.isEmpty) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Keranjang masih kosong.')),
        );
      return;
    }

    final selectedMethod = await showWeCafePaymentMethodDialog(context);
    if (selectedMethod == null || !context.mounted) {
      return;
    }

    ref.read(cartControllerProvider.notifier).setPaymentMethod(selectedMethod);
    context.push('/payment');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartControllerProvider);
    final tableState = ref.watch(tableControllerProvider);
    final isOffline = switch (ref.watch(cafeInfoOfflineProvider)) {
      AsyncData(:final value) => value,
      _ => false,
    };

    final activeTable = tableNumber ?? tableState.tableNumber;
    final backFallback = activeTable != null ? '/order?table=$activeTable' : '/';

    return WeCafeBackScope(
      fallbackRoute: backFallback,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: activeTable == null
              ? Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.lg,
                        0,
                      ),
                      child: WeCafeHeader(
                        badgeMode: WeCafeHeaderBadgeMode.none,
                        onBack: () => navigateBackOrFallback(
                          context,
                          fallbackRoute: '/',
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: EmptyErrorView.empty(
                          title: 'Belum Ada Nomor Meja',
                          message:
                              'Silakan scan QR meja terlebih dahulu sebelum melanjutkan checkout.',
                          icon: Icons.qr_code_scanner_rounded,
                          actionLabel: 'Scan QR Meja',
                          onAction: () => context.push('/scan'),
                        ),
                      ),
                    ),
                  ],
                )
              : CartAndBillPreview(
                  tableNumber: activeTable,
                  items: cartState.items
                      .map((item) => item.toPreviewCartItem())
                      .toList(),
                  totalPrice: cartState.totalPrice,
                  isOffline: isOffline,
                  onTapTableBadge: () => context.push('/scan'),
                  onBackToMenu: () => navigateBackOrFallback(
                    context,
                    fallbackRoute: backFallback,
                  ),
                  onUpdateQuantity: (previewMenu, delta) {
                    final existing = cartState.items
                        .cast<CartItem?>()
                        .firstWhere(
                          (item) => item?.menu.id == previewMenu.id,
                          orElse: () => null,
                        );
                    final domainMenu =
                        existing?.menu ?? previewMenu.toDomainMenuItem();
                    ref
                        .read(cartControllerProvider.notifier)
                        .updateQuantity(domainMenu, delta);
                  },
                  onUpdateNotes: (menuId, notes) => ref
                      .read(cartControllerProvider.notifier)
                      .updateNotes(menuId, notes),
                  onPayNow: () =>
                      unawaited(_handlePayNow(context, ref, cartState)),
                  onRetryOffline: () =>
                      ref.invalidate(cafeInfoOfflineProvider),
                ),
        ),
      ),
    );
  }
}
