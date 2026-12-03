import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/core/models/preview_mappers.dart';
import 'package:wecafe/core/router/app_navigation.dart';
import 'package:wecafe/design_system/app_theme.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/design_system/preview/shared_preview_widgets.dart';
import 'package:wecafe/design_system/widgets/empty_error_view.dart';
import 'package:wecafe/design_system/widgets/loading_skeleton.dart';
import 'package:wecafe/features/cafe_info/presentation/providers/cafe_info_providers.dart';
import 'package:wecafe/features/catalog/presentation/controllers/menu_controller.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';
import 'package:wecafe/features/checkout/presentation/controllers/cart_controller.dart';

/// Smart screen wrapping Member 1's [MenuCatalogPreview] at `/order`.
class MenuCatalogScreen extends ConsumerStatefulWidget {
  const MenuCatalogScreen({
    super.key,
    this.tableNumber,
  });

  /// Table number parsed from `/order?table=N`, or `null` to read from [TableController].
  final int? tableNumber;

  @override
  ConsumerState<MenuCatalogScreen> createState() => _MenuCatalogScreenState();
}

class _MenuCatalogScreenState extends ConsumerState<MenuCatalogScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) {
        return;
      }
      unawaited(ref.read(menuControllerProvider.notifier).loadMenusIfNeeded());
      final routeTable = widget.tableNumber;
      if (routeTable != null) {
        unawaited(
          ref
              .read(tableControllerProvider.notifier)
              .syncTableFromRoute(routeTable),
        );
      }
    });
  }

  void _handleOpenCart(BuildContext context, CartState cartState) {
    if (cartState.isEmpty) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal 1 menu terlebih dahulu.'),
          ),
        );
      return;
    }
    context.push('/cart');
  }

  @override
  Widget build(BuildContext context) {
    final menuState = ref.watch(menuControllerProvider);
    final cartState = ref.watch(cartControllerProvider);
    final tableState = ref.watch(tableControllerProvider);
    final isDeviceOffline = switch (ref.watch(cafeInfoOfflineProvider)) {
      AsyncData(:final value) => value,
      _ => false,
    };

    final effectiveTable = widget.tableNumber ?? tableState.tableNumber;
    final backFallback = effectiveTable != null ? '/?table=$effectiveTable' : '/';

    return WeCafeBackScope(
      fallbackRoute: backFallback,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              WeCafeBackBar(fallbackRoute: backFallback),
              Expanded(
                child: _buildBody(
                  context: context,
                  effectiveTable: effectiveTable,
                  backFallback: backFallback,
                  menuState: menuState,
                  cartState: cartState,
                  isDeviceOffline: isDeviceOffline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required int? effectiveTable,
    required String backFallback,
    required MenuState menuState,
    required CartState cartState,
    required bool isDeviceOffline,
  }) {
    if (effectiveTable == null) {
      return Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              0,
            ),
            child: WeCafeHeader(badgeMode: WeCafeHeaderBadgeMode.none),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: EmptyErrorView.empty(
                title: 'Belum Ada Nomor Meja',
                message:
                    'Silakan scan QR meja atau masukkan nomor meja terlebih dahulu sebelum memesan.',
                icon: Icons.qr_code_scanner_rounded,
                actionLabel: 'Scan QR Meja',
                onAction: () => context.push('/scan'),
              ),
            ),
          ),
        ],
      );
    }

    if (menuState.isLoading && menuState.menus.isEmpty) {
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
              tableNumber: effectiveTable,
              onTapBadge: () => context.push('/scan'),
            ),
          ),
          const WeCafeSectionTitleBar(title: 'Menu'),
          const Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: MenuGridSkeleton(),
            ),
          ),
        ],
      );
    }

    if (menuState.errorMessage != null && menuState.menus.isEmpty) {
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
              tableNumber: effectiveTable,
              onTapBadge: () => context.push('/scan'),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: EmptyErrorView.error(
                title: 'Gagal Memuat Menu',
                message: menuState.errorMessage,
                onAction: () =>
                    unawaited(ref.read(menuControllerProvider.notifier).loadMenus()),
              ),
            ),
          ),
        ],
      );
    }

    return MenuCatalogPreview(
      tableNumber: effectiveTable,
      categories: menuState.categories,
      selectedCategory: menuState.selectedCategory,
      searchQuery: menuState.searchQuery,
      menus: menuState.menus.map((menu) => menu.toPreviewMenuItem()).toList(),
      cart: cartState.items.map((item) => item.toPreviewCartItem()).toList(),
      cartTotalCount: cartState.totalCount,
      cartTotalPrice: cartState.totalPrice,
      isOffline: isDeviceOffline || menuState.isOfflineCache,
      onTapTableBadge: () => context.push('/scan'),
      onOpenInfo: () =>
          navigateBackOrFallback(context, fallbackRoute: backFallback),
      onOpenHistory: () => context.push('/orders/history'),
      onSelectCategory: (category) =>
          ref.read(menuControllerProvider.notifier).selectCategory(category),
      onSearchChanged: (query) =>
          ref.read(menuControllerProvider.notifier).setSearchQuery(query),
      onUpdateQuantity: (previewMenu, delta) {
        final domainMenu = menuState.menus.cast<MenuItem?>().firstWhere(
              (item) => item?.id == previewMenu.id,
              orElse: () => null,
            ) ??
            previewMenu.toDomainMenuItem();
        ref
            .read(cartControllerProvider.notifier)
            .updateQuantity(domainMenu, delta);
      },
      onOpenCart: () => _handleOpenCart(context, cartState),
      onRetryOffline: () {
        ref.invalidate(cafeInfoOfflineProvider);
        unawaited(ref.read(menuControllerProvider.notifier).loadMenus());
      },
    );
  }
}
