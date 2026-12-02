import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:wecafe/core/router/app_navigation.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/design_system/preview/shared_preview_widgets.dart';
import 'package:wecafe/design_system/widgets/empty_error_view.dart';
import 'package:wecafe/features/cafe_info/presentation/providers/cafe_info_providers.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';
import 'package:wecafe/features/checkout/presentation/controllers/cart_controller.dart';

/// Smart screen wrapping Member 1's [PaymentPreview] (`Cash` / `Qris`)
/// plus a live `MobileScanner` bottom sheet for scanning QRIS payloads.
class PaymentScreen extends ConsumerWidget {
  const PaymentScreen({
    super.key,
    this.tableNumber,
    this.scannerPreviewOverride,
  });

  final int? tableNumber;

  /// Optional modal builder override used by widget tests to simulate QRIS scans.
  final WidgetBuilder? scannerPreviewOverride;

  void _showSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openQrisScanner(BuildContext context, WidgetRef ref) async {
    final rawPayload = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: scannerPreviewOverride ?? (_) => const _LiveQrisCameraSheet(),
    );

    if (rawPayload == null || rawPayload.trim().isEmpty || !context.mounted) {
      return;
    }

    final ok = ref
        .read(cartControllerProvider.notifier)
        .applyScannedQris(rawPayload);
    if (ok && context.mounted) {
      final scan = ref.read(cartControllerProvider).qrisScanResult;
      _showSnackBar(
        context,
        'QRIS terverifikasi: ${scan?.displayLabel ?? 'Siap dikirim'}',
      );
    }
  }

  Future<void> _handleConfirmCheckout(
    BuildContext context,
    WidgetRef ref, {
    required int activeTableId,
    required int activeTableNumber,
  }) async {
    final result = await ref
        .read(cartControllerProvider.notifier)
        .submitOrder(tableId: activeTableId);

    if (result == null || !context.mounted) {
      return;
    }

    final paddedTable = activeTableNumber.toString().padLeft(2, '0');
    _showSnackBar(
      context,
      result.isQueuedOffline
          ? 'Offline: pesanan Meja #$paddedTable masuk antrean sinkronisasi.'
          : 'Pesanan Meja #$paddedTable berhasil dikirim ke kasir.',
    );

    context.go('/order-status/${result.order.id}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartControllerProvider);
    final tableState = ref.watch(tableControllerProvider);
    final isOffline = switch (ref.watch(cafeInfoOfflineProvider)) {
      AsyncData(:final value) => value,
      _ => false,
    };

    final activeTableNumber = tableNumber ?? tableState.tableNumber;
    final activeTableId = tableState.tableId ?? activeTableNumber;

    return WeCafeBackScope(
      fallbackRoute: '/cart',
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: _buildBody(
            context: context,
            ref: ref,
            cartState: cartState,
            activeTableNumber: activeTableNumber,
            activeTableId: activeTableId,
            isOffline: isOffline,
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required WidgetRef ref,
    required CartState cartState,
    required int? activeTableNumber,
    required int? activeTableId,
    required bool isOffline,
  }) {
    if (activeTableNumber == null || activeTableId == null) {
      return Column(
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
              onBack: () =>
                  navigateBackOrFallback(context, fallbackRoute: '/'),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: EmptyErrorView.empty(
                title: 'Belum Ada Nomor Meja',
                message:
                    'Silakan scan QR meja sebelum melanjutkan ke pembayaran.',
                icon: Icons.qr_code_scanner_rounded,
                actionLabel: 'Scan QR Meja',
                onAction: () => context.push('/scan'),
              ),
            ),
          ),
        ],
      );
    }

    if (cartState.isEmpty && !cartState.isSubmitting) {
      return Column(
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
              tableNumber: activeTableNumber,
              onTapBadge: () => context.push('/scan'),
              onBack: () =>
                  navigateBackOrFallback(context, fallbackRoute: '/cart'),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: EmptyErrorView.empty(
                title: 'Keranjang Masih Kosong',
                message:
                    'Pilih menu terlebih dahulu sebelum melanjutkan ke pembayaran.',
                icon: Icons.shopping_cart_outlined,
                actionLabel: 'Lihat Menu',
                onAction: () => navigateBackOrFallback(
                  context,
                  fallbackRoute: '/order?table=$activeTableNumber',
                ),
              ),
            ),
          ),
        ],
      );
    }

    final scannedQris = cartState.qrisScanResult;

    return Column(
      children: [
        if (cartState.isSubmitting) const LinearProgressIndicator(minHeight: 3),
        if (cartState.errorMessage != null)
          Container(
            key: const Key('payment_error_banner'),
            width: double.infinity,
            color: AppColors.errorBg,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.error,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    cartState.errorMessage!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      ref.read(cartControllerProvider.notifier).clearError(),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ),
        if (cartState.isQris && scannedQris != null)
          Container(
            key: const Key('qris_verified_banner'),
            width: double.infinity,
            color: AppColors.statusPaidBg,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.statusPaidText,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    scannedQris.amount != null
                        ? 'QRIS terverifikasi: ${scannedQris.displayLabel} (Rp ${scannedQris.amount})'
                        : 'QRIS terverifikasi: ${scannedQris.displayLabel}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.statusPaidText,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => ref
                      .read(cartControllerProvider.notifier)
                      .clearScannedQris(),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.statusPaidText,
                  ),
                  tooltip: 'Hapus scan QRIS',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        Expanded(
          child: PaymentPreview(
            tableNumber: activeTableNumber,
            paymentMethod: cartState.paymentMethod,
            totalPrice: cartState.totalPrice,
            itemCount: cartState.totalCount,
            isOffline: isOffline,
            onTapTableBadge: () => context.push('/scan'),
            onBackToCart: () =>
                navigateBackOrFallback(context, fallbackRoute: '/cart'),
            onSwitchMethod: (method) => ref
                .read(cartControllerProvider.notifier)
                .setPaymentMethod(method),
            onConfirmPayment: () => unawaited(
              _handleConfirmCheckout(
                context,
                ref,
                activeTableId: activeTableId,
                activeTableNumber: activeTableNumber,
              ),
            ),
            onRetryOffline: () => ref.invalidate(cafeInfoOfflineProvider),
          ),
        ),
        if (cartState.isQris)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceSubtle,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: OutlinedButton.icon(
              key: const Key('scan_qris_button'),
              onPressed: cartState.isSubmitting
                  ? null
                  : () => unawaited(_openQrisScanner(context, ref)),
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
              label: Text(
                cartState.hasVerifiedQris
                    ? 'Scan Ulang QRIS'
                    : 'Scan QRIS Pembayaran',
              ),
            ),
          ),
      ],
    );
  }
}

class _LiveQrisCameraSheet extends StatefulWidget {
  const _LiveQrisCameraSheet();

  @override
  State<_LiveQrisCameraSheet> createState() => _LiveQrisCameraSheetState();
}

class _LiveQrisCameraSheetState extends State<_LiveQrisCameraSheet> {
  final MobileScannerController _controller = MobileScannerController();
  bool _hasDetected = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasDetected) {
      return;
    }
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw != null && raw.isNotEmpty) {
        _hasDetected = true;
        if (mounted) {
          Navigator.of(context).pop(raw);
        }
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Arahkan Kamera ke QRIS Pembayaran',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => unawaited(_controller.toggleTorch()),
                icon: const Icon(
                  Icons.flash_on_rounded,
                  color: AppColors.rosePrimaryDark,
                ),
                tooltip: 'Flash',
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.rosePrimaryDark,
                ),
                tooltip: 'Tutup',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: AspectRatio(
              aspectRatio: 1,
              child: MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
