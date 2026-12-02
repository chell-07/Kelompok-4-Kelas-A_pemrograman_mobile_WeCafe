import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:wecafe/core/router/app_navigation.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/features/cafe_info/presentation/providers/cafe_info_providers.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';

/// Smart screen wrapping Member 1's [QrEntryPreview] + live [MobileScanner] sheet.
class QrScannerScreen extends ConsumerWidget {
  const QrScannerScreen({
    super.key,
    this.cameraSheetBuilder,
  });

  /// Optional modal builder override for widget tests.
  final WidgetBuilder? cameraSheetBuilder;

  Future<void> _handleTableNumber(
    BuildContext context,
    WidgetRef ref,
    int tableNumber,
  ) async {
    final ok = await ref
        .read(tableControllerProvider.notifier)
        .selectTableByNumber(tableNumber);
    if (!ok || !context.mounted) {
      return;
    }

    final activeNumber =
        ref.read(tableControllerProvider).tableNumber ?? tableNumber;
    context.go('/?table=$activeNumber');
  }

  Future<void> _handleQrRawValue(
    BuildContext context,
    WidgetRef ref,
    String rawQr,
  ) async {
    final ok = await ref
        .read(tableControllerProvider.notifier)
        .selectTableFromQr(rawQr);
    if (!ok || !context.mounted) {
      return;
    }

    final activeNumber = ref.read(tableControllerProvider).tableNumber;
    if (activeNumber != null) {
      context.go('/?table=$activeNumber');
    }
  }

  Future<void> _openCameraScanner(BuildContext context, WidgetRef ref) async {
    final rawValue = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: cameraSheetBuilder ?? (_) => const _LiveQrCameraSheet(),
    );

    if (rawValue != null && rawValue.isNotEmpty && context.mounted) {
      await _handleQrRawValue(context, ref, rawValue);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableState = ref.watch(tableControllerProvider);
    final isOffline = switch (ref.watch(cafeInfoOfflineProvider)) {
      AsyncData(:final value) => value,
      _ => false,
    };

    return WeCafeBackScope(
      fallbackRoute: '/splash',
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              const WeCafeBackBar(fallbackRoute: '/splash'),
              if (tableState.isValidating)
                const LinearProgressIndicator(minHeight: 3),
            if (tableState.errorMessage != null)
              Container(
                key: const Key('table_error_banner'),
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
                        tableState.errorMessage!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(tableControllerProvider.notifier).clearError(),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: QrEntryPreview(
                isOffline: isOffline,
                onScanTable: (tableNum) =>
                    unawaited(_handleTableNumber(context, ref, tableNum)),
                onEnterWithoutTable: () {
                  ref.read(tableControllerProvider.notifier).clearTable();
                  context.go('/');
                },
                onOpenLoginWithEmail: () => context.push('/auth'),
                onRetryOffline: () => ref.invalidate(cafeInfoOfflineProvider),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceSubtle,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: OutlinedButton.icon(
                key: const Key('open_camera_scanner_button'),
                onPressed: tableState.isValidating
                    ? null
                    : () => unawaited(_openCameraScanner(context, ref)),
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: const Text('Buka Kamera Scan QR'),
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveQrCameraSheet extends StatefulWidget {
  const _LiveQrCameraSheet();

  @override
  State<_LiveQrCameraSheet> createState() => _LiveQrCameraSheetState();
}

class _LiveQrCameraSheetState extends State<_LiveQrCameraSheet> {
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
                  'Arahkan Kamera ke QR Meja',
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
