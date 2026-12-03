import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/core/config/env.dart';
import 'package:wecafe/core/router/app_navigation.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/design_system/preview/shared_preview_widgets.dart';
import 'package:wecafe/features/cafe_info/presentation/providers/cafe_info_providers.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';

/// Smart screen wrapping Member 1's [LandingDashboardPreview] at `/`.
class LandingScreen extends ConsumerWidget {
  const LandingScreen({
    super.key,
    this.tableNumber,
    this.loggedInEmail,
  });

  /// Active table number selected from QR entry, or `null` in NoTable mode.
  final int? tableNumber;

  /// Optional email label displayed in the header account action.
  final String? loggedInEmail;

  void _showFailureSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _launchExternalLink(
    BuildContext context,
    WidgetRef ref, {
    required String rawUrl,
    required String failureMessage,
  }) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      _showFailureSnackBar(context, failureMessage);
      return;
    }

    var launched = false;
    try {
      launched = await ref.read(externalUrlLauncherProvider)(uri);
    } catch (_) {
      launched = false;
    }

    if (!launched && context.mounted) {
      _showFailureSnackBar(context, failureMessage);
    }
  }

  Future<void> _handleOrderHere(BuildContext context, int? activeTable) async {
    if (activeTable == null) {
      final shouldOpenScanner = await showWeCafeNoTableDialog(context);
      if (shouldOpenScanner == true && context.mounted) {
        context.push('/scan');
      }
      return;
    }
    context.push('/order?table=$activeTable');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTableNumber =
        tableNumber ?? ref.watch(tableControllerProvider).tableNumber;
    final isOffline = switch (ref.watch(cafeInfoOfflineProvider)) {
      AsyncData(:final value) => value,
      _ => false,
    };

    return WeCafeBackScope(
      fallbackRoute: '/scan',
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              const WeCafeBackBar(fallbackRoute: '/scan'),
              Expanded(
                child: LandingDashboardPreview(
                  tableNumber: activeTableNumber,
                  loggedInEmail: loggedInEmail,
                  isOffline: isOffline,
                  onTapTableBadge: () => context.push('/scan'),
                  onOpenAuth: () => context.push('/auth'),
                  onOpenHistory: () => context.push('/orders/history'),
                  onOpenMaps: () => unawaited(
                    _launchExternalLink(
                      context,
                      ref,
                      rawUrl: Env.googleMapsUrl,
                      failureMessage: 'Tidak dapat membuka Google Maps.',
                    ),
                  ),
                  onWriteReview: () => unawaited(
                    _launchExternalLink(
                      context,
                      ref,
                      rawUrl: Env.googleReviewUrl,
                      failureMessage:
                          'Tidak dapat membuka halaman ulasan Google.',
                    ),
                  ),
                  onOrderHere: () =>
                      unawaited(_handleOrderHere(context, activeTableNumber)),
                  onRetryOffline: () => ref.invalidate(cafeInfoOfflineProvider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
