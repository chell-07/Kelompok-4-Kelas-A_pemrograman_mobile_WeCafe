import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/advance_dart.dart';
import '../core/models/cafe_account.dart';
import '../core/providers/backend_providers.dart';
import '../core/repositories/cafe_auth_repository.dart';
import 'app_theme.dart';
import 'preview/customer_preview_views.dart';
import 'preview/preview_models.dart';
import 'preview/shared_preview_widgets.dart';
import 'preview/staff_preview_views.dart';
import 'widgets/widgets.dart';

export 'preview/preview_models.dart';

/// Interactive WeCafe preview flow across customer and staff screens.
///
/// Developer preview controls (screen switcher & state simulator) stay hidden
/// until the user long-presses the `WeCafe` logo in the header.
class UiPreviewGallery extends ConsumerStatefulWidget {
  const UiPreviewGallery({super.key});

  @override
  ConsumerState<UiPreviewGallery> createState() => _UiPreviewGalleryState();
}

class _UiPreviewGalleryState extends ConsumerState<UiPreviewGallery> {
  PreviewScreenTarget _selectedTarget = PreviewScreenTarget.splash;
  PreviewViewState _selectedState = PreviewViewState.normal;

  // Shared live session state across Customer, Cashier, and Kitchen
  PreviewUserRole _activeRole = PreviewUserRole.customer;
  int? _tableNumber;
  String? _loggedInEmail;
  String _selectedCategory = PreviewDummyData.categories.first;
  String _searchQuery = '';
  late List<PreviewCartItem> _cart = List<PreviewCartItem>.from(
    PreviewDummyData.initialCartItems,
  );
  String _selectedPaymentMethod = 'Qris';
  late List<PreviewOrderModel> _orders = List<PreviewOrderModel>.from(
    PreviewDummyData.orders,
  );
  late String _activeCustomerOrderId = PreviewDummyData.orders.first.id;
  late String _activeCashierOrderId = PreviewDummyData.orders.first.id;

  int get _cartTotalCount =>
      _cart.fold<int>(0, (sum, item) => sum + item.quantity);

  int get _cartTotalPrice => _cart.fold<int>(
    0,
    (sum, item) => sum + (item.menu.price * item.quantity),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_restoreSession());
    });
  }

  Future<void> _restoreSession() async {
    try {
      final account = await ref
          .read(cafeAuthRepositoryProvider)
          .currentAccount();
      if (account != null && mounted) {
        _completeAuthentication(account);
      }
    } on AuthException catch (error) {
      if (mounted) {
        _showFeedback(
          CafeAuthRepository.messageForAuthException(error, registering: false),
        );
      }
    } on ClientException {
      if (mounted) _showFeedback('Tidak dapat memuat sesi. Periksa koneksi.');
    } on TimeoutException {
      if (mounted) _showFeedback('Server tidak merespons. Coba lagi nanti.');
    } on PostgrestException catch (error) {
      if (mounted) {
        _showFeedback('Gagal memuat profil akun: ${error.message}');
      }
    } on FormatException catch (error) {
      if (mounted) _showFeedback(error.message);
    } on AccountProfileNotFoundException {
      if (mounted) {
        _showFeedback('Profil akun tidak dapat dibuat. Hubungi administrator.');
      }
    }
  }

  PreviewOrderModel get _activeCustomerOrder => _orders.firstWhere(
    (order) => order.id == _activeCustomerOrderId,
    orElse: () => _orders.first,
  );

  PreviewOrderModel get _activeCashierOrder => _orders.firstWhere(
    (order) => order.id == _activeCashierOrderId,
    orElse: () => _orders.first,
  );

  void _showFeedback(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1700),
        ),
      );
  }

  void _navigateTo(PreviewScreenTarget target) {
    setState(() => _selectedTarget = target);
  }

  String _currentTimeLabel() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<PreviewAuthResult> _handleAuthenticate(
    String email,
    String password,
  ) async {
    try {
      final account = await ref
          .read(cafeAuthRepositoryProvider)
          .signIn(email: email, password: password);
      return _completeAuthentication(account);
    } on AuthException catch (error) {
      return PreviewAuthResult.failure(
        CafeAuthRepository.messageForAuthException(error, registering: false),
      );
    } on ClientException {
      return const PreviewAuthResult.failure(
        'Tidak dapat terhubung. Periksa koneksi internet lalu coba lagi.',
      );
    } on TimeoutException {
      return const PreviewAuthResult.failure(
        'Server tidak merespons. Coba lagi sebentar lagi.',
      );
    } on PostgrestException catch (error) {
      return PreviewAuthResult.failure(
        'Gagal memuat profil akun: ${error.message}',
      );
    } on FormatException catch (error) {
      return PreviewAuthResult.failure(error.message);
    } on AccountProfileNotFoundException {
      return const PreviewAuthResult.failure(
        'Profil akun tidak ditemukan. Hubungi administrator.',
      );
    }
  }

  Future<PreviewAuthResult> _handleRegistration(
    String username,
    String email,
    String password,
  ) async {
    try {
      final account = await ref
          .read(cafeAuthRepositoryProvider)
          .registerCustomer(
            username: username,
            email: email,
            password: password,
          );
      if (account == null) {
        _showFeedback(
          'Akun dibuat. Periksa email untuk konfirmasi, lalu login.',
        );
        return PreviewAuthResult.confirmationRequired(
          email: email.trim().toLowerCase(),
        );
      }
      return _completeAuthentication(account);
    } on AuthException catch (error) {
      return PreviewAuthResult.failure(
        CafeAuthRepository.messageForAuthException(error, registering: true),
      );
    } on ClientException {
      return const PreviewAuthResult.failure(
        'Tidak dapat terhubung. Periksa koneksi internet lalu coba lagi.',
      );
    } on TimeoutException {
      return const PreviewAuthResult.failure(
        'Server tidak merespons. Coba lagi sebentar lagi.',
      );
    } on PostgrestException catch (error) {
      return PreviewAuthResult.failure(
        'Gagal membuat atau memuat profil akun: ${error.message}',
      );
    } on FormatException catch (error) {
      return PreviewAuthResult.failure(error.message);
    } on AccountProfileNotFoundException {
      return const PreviewAuthResult.failure(
        'Profil akun tidak ditemukan. Hubungi administrator.',
      );
    }
  }

  PreviewAuthResult _completeAuthentication(CafeAccount account) {
    final role = switch (account.role) {
      UserRole.customer => PreviewUserRole.customer,
      UserRole.admin => PreviewUserRole.kitchen,
    };
    setState(() {
      _activeRole = role;
      _loggedInEmail = account.email;
      switch (role) {
        case PreviewUserRole.kitchen:
          _selectedTarget = PreviewScreenTarget.kitchenDashboard;
        case PreviewUserRole.cashier:
          _selectedTarget = PreviewScreenTarget.cashierDashboard;
        case PreviewUserRole.customer:
          _selectedTarget = PreviewScreenTarget.landing;
      }
    });

    switch (role) {
      case PreviewUserRole.kitchen:
        _showFeedback('Selamat datang di Kitchen Mode');
      case PreviewUserRole.cashier:
        _showFeedback('Selamat datang di Cashier Mode');
      case PreviewUserRole.customer:
        _showFeedback(
          _tableNumber == null
              ? 'Berhasil masuk • Pilih meja untuk mulai memesan'
              : 'Berhasil masuk • Meja #$_tableNumber',
        );
    }
    return PreviewAuthResult.success(role: role, email: account.email ?? '');
  }

  Future<void> _logoutToEntry() async {
    try {
      await ref.read(cafeAuthRepositoryProvider).signOut();
    } on AuthException catch (error) {
      _showFeedback('Gagal keluar: ${error.message}');
      return;
    } on ClientException {
      _showFeedback('Gagal keluar karena koneksi internet terputus.');
      return;
    }
    setState(() {
      _activeRole = PreviewUserRole.customer;
      _loggedInEmail = null;
      _selectedTarget = PreviewScreenTarget.qrEntry;
    });
    _showFeedback('Berhasil keluar');
  }

  void _setTableAndEnterDashboard(int tableNumber) {
    setState(() {
      _activeRole = PreviewUserRole.customer;
      _tableNumber = tableNumber;
      _selectedTarget = PreviewScreenTarget.landing;
    });
    _showFeedback('Meja #${tableNumber.toString().padLeft(2, '0')} dipilih');
  }

  void _enterWithoutTable() {
    setState(() {
      _activeRole = PreviewUserRole.customer;
      _tableNumber = null;
      _selectedTarget = PreviewScreenTarget.landing;
    });
  }

  Future<void> _handleOrderHerePressed() async {
    if (_tableNumber == null) {
      final shouldReturnToEntry = await showWeCafeNoTableDialog(context);
      if (shouldReturnToEntry == true && mounted) {
        _navigateTo(PreviewScreenTarget.qrEntry);
      }
      return;
    }
    _navigateTo(PreviewScreenTarget.menuCatalog);
  }

  void _updateCartQuantity(PreviewMenuItem menu, int delta) {
    setState(() {
      final index = _cart.indexWhere((item) => item.menu.id == menu.id);
      if (index == -1 && delta > 0) {
        _cart = <PreviewCartItem>[
          ..._cart,
          PreviewCartItem(menu: menu, quantity: delta),
        ];
        return;
      }
      if (index == -1) return;

      final current = _cart[index];
      final nextQty = current.quantity + delta;
      final updated = List<PreviewCartItem>.from(_cart);
      if (nextQty <= 0) {
        updated.removeAt(index);
      } else {
        updated[index] = current.copyWith(quantity: nextQty);
      }
      _cart = updated;
    });
  }

  void _updateCartNotes(String menuId, String notes) {
    final index = _cart.indexWhere((item) => item.menu.id == menuId);
    if (index == -1) return;
    setState(() {
      final updated = List<PreviewCartItem>.from(_cart);
      updated[index] = updated[index].copyWith(notes: notes);
      _cart = updated;
    });
  }

  Future<void> _handlePayNowPressed() async {
    if (_cart.isEmpty) {
      _showFeedback('Keranjang masih kosong.');
      return;
    }
    final method = await showWeCafePaymentMethodDialog(context);
    if (method != null && mounted) {
      setState(() {
        _selectedPaymentMethod = method;
        _selectedTarget = PreviewScreenTarget.payment;
      });
    }
  }

  void _confirmCustomerPayment() {
    if (_cart.isEmpty) {
      _showFeedback('Keranjang kosong.');
      return;
    }
    final table = _tableNumber ?? 23;
    final stamp = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    final newOrderId = 'ord-${table.toString().padLeft(2, '0')}$stamp';

    final newOrder = PreviewOrderModel(
      id: newOrderId,
      tableNumber: table,
      status: 'pending',
      totalPrice: _cartTotalPrice,
      createdAtLabel: _currentTimeLabel(),
      paymentMethod: _selectedPaymentMethod,
      isPaid: false,
      kitchenCompleted: false,
      items: List<PreviewOrderItem>.generate(_cart.length, (i) {
        final cartItem = _cart[i];
        return PreviewOrderItem(
          id: '$newOrderId-item-$i',
          menuName: cartItem.menu.name,
          quantity: cartItem.quantity,
          price: cartItem.menu.price,
          notes: cartItem.notes,
        );
      }),
    );

    setState(() {
      _orders = <PreviewOrderModel>[newOrder, ..._orders];
      _activeCustomerOrderId = newOrder.id;
      _activeCashierOrderId = newOrder.id;
      _cart = <PreviewCartItem>[];
      _selectedTarget = PreviewScreenTarget.orderStatus;
    });
    _showFeedback(
      'Pesanan Meja #${newOrder.paddedTable} berhasil dikirim ke kasir',
    );
  }

  void _saveCashierPaymentStatus(String orderId, bool isPaid) {
    final nowLabel = _currentTimeLabel();
    setState(() {
      _orders = _orders.map((order) {
        if (order.id != orderId) return order;
        if (isPaid) {
          return order.copyWith(
            isPaid: true,
            status: order.kitchenCompleted ? 'paid' : 'preparing',
            paidAtLabel: order.paidAtLabel ?? nowLabel,
          );
        }
        return order.copyWith(
          isPaid: false,
          kitchenCompleted: false,
          status: 'pending',
        );
      }).toList();
      _selectedTarget = PreviewScreenTarget.cashierDashboard;
    });
    _showFeedback(
      isPaid
          ? 'Pembayaran lunas • Pesanan diteruskan ke Dapur'
          : 'Status diperbarui: Belum Dibayar',
    );
  }

  void _toggleKitchenItem(String orderId, String itemId) {
    setState(() {
      _orders = _orders.map((order) {
        if (order.id != orderId) return order;
        final updatedItems = order.items
            .map(
              (item) => item.id == itemId
                  ? item.copyWith(isKitchenDone: !item.isKitchenDone)
                  : item,
            )
            .toList();
        return order.copyWith(items: updatedItems);
      }).toList();
    });
  }

  void _confirmKitchenFinish(String orderId) {
    setState(() {
      _orders = _orders.map((order) {
        if (order.id != orderId) return order;
        final allDoneItems = order.items
            .map((item) => item.copyWith(isKitchenDone: true))
            .toList();
        return order.copyWith(
          items: allDoneItems,
          kitchenCompleted: true,
          status: 'paid',
        );
      }).toList();
    });
    _showFeedback('Pesanan selesai dimasak dan siap disajikan');
  }

  /// Hidden preview tools sheet opened by long-pressing the `WeCafe` logo.
  void _openHiddenPreviewTools() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Preview Navigator',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.rosePrimaryDark,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _tableNumber = _tableNumber == null ? 23 : null;
                            });
                            setSheetState(() {});
                          },
                          child: Text(
                            _tableNumber == null
                                ? 'Set Meja #23'
                                : 'Reset Tanpa Meja',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Aktif: ${_activeRole.label} • ${_tableNumber == null ? 'Tanpa Meja' : 'Meja #$_tableNumber'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Lompat ke Layar',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.rosePrimaryDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: PreviewScreenTarget.values.map((target) {
                        return ChoiceChip(
                          label: Text(target.label),
                          selected: _selectedTarget == target,
                          onSelected: (_) {
                            Navigator.of(sheetContext).pop();
                            _navigateTo(target);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Simulasi State UI',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.rosePrimaryDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: PreviewViewState.values.map((state) {
                        return ChoiceChip(
                          label: Text(state.label),
                          selected: _selectedState == state,
                          onSelected: (_) {
                            Navigator.of(sheetContext).pop();
                            setState(() => _selectedState = state);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: _buildCurrentScreen()),
    );
  }

  Widget _buildCurrentScreen() {
    if (_selectedTarget == PreviewScreenTarget.designSystem) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            WeCafeHeader(
              badgeMode: WeCafeHeaderBadgeMode.none,
              onBack: () => _navigateTo(PreviewScreenTarget.splash),
              onLongPressLogo: _openHiddenPreviewTools,
            ),
            const SizedBox(height: AppSpacing.md),
            _DesignSystemCatalog(
              viewState: _selectedState,
              onTriggerCallback: (name) => _showFeedback(name),
            ),
          ],
        ),
      );
    }

    if (_selectedState == PreviewViewState.loading) {
      return _StatePreviewWrapper(
        target: _selectedTarget,
        tableNumber: _tableNumber,
        onTapTable: () => _navigateTo(PreviewScreenTarget.qrEntry),
        onLongPressLogo: _openHiddenPreviewTools,
        child: _buildLoadingPlaceholder(_selectedTarget),
      );
    }

    if (_selectedState == PreviewViewState.empty) {
      return _StatePreviewWrapper(
        target: _selectedTarget,
        tableNumber: _tableNumber,
        onTapTable: () => _navigateTo(PreviewScreenTarget.qrEntry),
        onLongPressLogo: _openHiddenPreviewTools,
        child: EmptyErrorView.empty(
          title: 'Data ${_selectedTarget.label} Kosong',
          message: 'Belum ada data untuk ditampilkan saat ini.',
          icon: Icons.local_cafe_outlined,
          actionLabel: 'Kembali',
          onAction: () {
            setState(() {
              _selectedState = PreviewViewState.normal;
              _selectedTarget = PreviewScreenTarget.qrEntry;
            });
          },
        ),
      );
    }

    if (_selectedState == PreviewViewState.error) {
      return _StatePreviewWrapper(
        target: _selectedTarget,
        tableNumber: _tableNumber,
        onTapTable: () => _navigateTo(PreviewScreenTarget.qrEntry),
        onLongPressLogo: _openHiddenPreviewTools,
        child: EmptyErrorView.error(
          title: 'Gagal Memuat Data',
          message: 'Periksa koneksi internet Anda lalu coba lagi.',
          onAction: () {
            setState(() => _selectedState = PreviewViewState.normal);
          },
        ),
      );
    }

    final isOffline = _selectedState == PreviewViewState.offline;

    switch (_selectedTarget) {
      case PreviewScreenTarget.splash:
        return SplashPreview(
          onContinue: () => _navigateTo(PreviewScreenTarget.qrEntry),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.qrEntry:
        return QrEntryPreview(
          isOffline: isOffline,
          onScanTable: _setTableAndEnterDashboard,
          onEnterWithoutTable: _enterWithoutTable,
          onOpenLoginWithEmail: () => _navigateTo(PreviewScreenTarget.auth),
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.auth:
        return AuthLoginPreview(
          isOffline: isOffline,
          currentEmail: _loggedInEmail,
          currentRole: _activeRole,
          onAuthenticate: _handleAuthenticate,
          onRegister: _handleRegistration,
          onBackToEntry: () => _navigateTo(PreviewScreenTarget.qrEntry),
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.landing:
        return LandingDashboardPreview(
          tableNumber: _tableNumber,
          loggedInEmail: _loggedInEmail,
          isOffline: isOffline,
          onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
          onOpenAuth: () => _navigateTo(PreviewScreenTarget.auth),
          onOpenHistory: () => _navigateTo(PreviewScreenTarget.orderHistory),
          onOpenMaps: () => _showFeedback(
            'Membuka Google Maps: ${PreviewCafeLocation.shortLocation} (${PreviewCafeLocation.coordinatesLabel})',
          ),
          onWriteReview: () =>
              _showFeedback('Membuka halaman ulasan Google untuk WeCafe'),
          onOrderHere: _handleOrderHerePressed,
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.menuCatalog:
        return MenuCatalogPreview(
          tableNumber: _tableNumber ?? 23,
          categories: PreviewDummyData.categories,
          selectedCategory: _selectedCategory,
          searchQuery: _searchQuery,
          menus: PreviewDummyData.menus,
          cart: _cart,
          cartTotalCount: _cartTotalCount,
          cartTotalPrice: _cartTotalPrice,
          isOffline: isOffline,
          onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
          onOpenInfo: () => _navigateTo(PreviewScreenTarget.landing),
          onOpenHistory: () => _navigateTo(PreviewScreenTarget.orderHistory),
          onSelectCategory: (cat) => setState(() => _selectedCategory = cat),
          onSearchChanged: (q) => setState(() => _searchQuery = q),
          onUpdateQuantity: _updateCartQuantity,
          onOpenCart: () => _navigateTo(PreviewScreenTarget.cartSheet),
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.cartSheet:
        return CartAndBillPreview(
          tableNumber: _tableNumber ?? 23,
          items: _cart,
          totalPrice: _cartTotalPrice,
          isOffline: isOffline,
          onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
          onBackToMenu: () => _navigateTo(PreviewScreenTarget.menuCatalog),
          onUpdateQuantity: _updateCartQuantity,
          onUpdateNotes: _updateCartNotes,
          onPayNow: _handlePayNowPressed,
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.payment:
        return PaymentPreview(
          tableNumber: _tableNumber ?? 23,
          paymentMethod: _selectedPaymentMethod,
          totalPrice: _cartTotalPrice,
          itemCount: _cartTotalCount,
          isOffline: isOffline,
          onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
          onBackToCart: () => _navigateTo(PreviewScreenTarget.cartSheet),
          onSwitchMethod: (method) =>
              setState(() => _selectedPaymentMethod = method),
          onConfirmPayment: _confirmCustomerPayment,
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.orderStatus:
        return CustomerOrderStatusPreview(
          order: _activeCustomerOrder,
          isOffline: isOffline,
          onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
          onOrderMore: () => _navigateTo(PreviewScreenTarget.menuCatalog),
          onViewHistory: () => _navigateTo(PreviewScreenTarget.orderHistory),
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.orderHistory:
        return CustomerOrderHistoryPreview(
          tableNumber: _tableNumber,
          orders: _orders,
          isOffline: isOffline,
          onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
          onBack: () => _navigateTo(PreviewScreenTarget.landing),
          onSelectOrder: (orderId) {
            setState(() {
              _activeCustomerOrderId = orderId;
              _selectedTarget = PreviewScreenTarget.orderStatus;
            });
          },
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.cashierDashboard:
        return CashierDashboardPreview(
          orders: _orders,
          isOffline: isOffline,
          onSelectOrder: (orderId) {
            setState(() {
              _activeCashierOrderId = orderId;
              _selectedTarget = PreviewScreenTarget.cashierOrderDetail;
            });
          },
          onOpenDailyTotal: () =>
              _navigateTo(PreviewScreenTarget.cashierDailyTotal),
          onLogout: _logoutToEntry,
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.cashierOrderDetail:
        return CashierOrderDetailPreview(
          order: _activeCashierOrder,
          isOffline: isOffline,
          onSavePaymentStatus: (isPaid) =>
              _saveCashierPaymentStatus(_activeCashierOrder.id, isPaid),
          onBack: () => _navigateTo(PreviewScreenTarget.cashierDashboard),
          onOpenDailyTotal: () =>
              _navigateTo(PreviewScreenTarget.cashierDailyTotal),
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.cashierDailyTotal:
        return CashierDailyTotalPreview(
          orders: _orders,
          isOffline: isOffline,
          onSelectOrder: (orderId) {
            setState(() {
              _activeCashierOrderId = orderId;
              _selectedTarget = PreviewScreenTarget.cashierOrderDetail;
            });
          },
          onBack: () => _navigateTo(PreviewScreenTarget.cashierDashboard),
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.kitchenDashboard:
        return KitchenDashboardPreview(
          orders: _orders,
          isOffline: isOffline,
          onToggleKitchenItem: _toggleKitchenItem,
          onConfirmKitchenOrderFinish: _confirmKitchenFinish,
          onLogout: _logoutToEntry,
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.designSystem:
        return const SizedBox.shrink();
    }
  }

  Widget _buildLoadingPlaceholder(PreviewScreenTarget target) {
    switch (target) {
      case PreviewScreenTarget.menuCatalog:
        return const MenuGridSkeleton(itemCount: 4);
      case PreviewScreenTarget.orderHistory:
      case PreviewScreenTarget.orderStatus:
      case PreviewScreenTarget.cashierDashboard:
      case PreviewScreenTarget.cashierDailyTotal:
      case PreviewScreenTarget.kitchenDashboard:
        return const OrderListSkeleton(itemCount: 3);
      case PreviewScreenTarget.splash:
      case PreviewScreenTarget.qrEntry:
      case PreviewScreenTarget.auth:
      case PreviewScreenTarget.landing:
      case PreviewScreenTarget.cartSheet:
      case PreviewScreenTarget.payment:
      case PreviewScreenTarget.cashierOrderDetail:
      case PreviewScreenTarget.designSystem:
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LoadingSkeleton(width: 180, height: 22),
                SizedBox(height: AppSpacing.md),
                LoadingSkeleton(width: double.infinity, height: 14),
                SizedBox(height: AppSpacing.sm),
                LoadingSkeleton(width: 240, height: 14),
                SizedBox(height: AppSpacing.lg),
                LoadingSkeleton(width: double.infinity, height: 48),
              ],
            ),
          ),
        );
    }
  }
}

class _StatePreviewWrapper extends StatelessWidget {
  const _StatePreviewWrapper({
    required this.target,
    required this.tableNumber,
    required this.onTapTable,
    required this.onLongPressLogo,
    required this.child,
  });

  final PreviewScreenTarget target;
  final int? tableNumber;
  final VoidCallback onTapTable;
  final VoidCallback onLongPressLogo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final badgeMode = switch (target) {
      PreviewScreenTarget.cashierDashboard ||
      PreviewScreenTarget.cashierOrderDetail ||
      PreviewScreenTarget.cashierDailyTotal => WeCafeHeaderBadgeMode.cashier,
      PreviewScreenTarget.kitchenDashboard => WeCafeHeaderBadgeMode.kitchen,
      PreviewScreenTarget.splash ||
      PreviewScreenTarget.qrEntry ||
      PreviewScreenTarget.auth => WeCafeHeaderBadgeMode.none,
      _ => WeCafeHeaderBadgeMode.table,
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          WeCafeHeader(
            badgeMode: badgeMode,
            tableNumber: tableNumber,
            onTapBadge: onTapTable,
            onLongPressLogo: onLongPressLogo,
          ),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}

// ============================================================================
// Design System Token Showcase (Accessible via long-press on WeCafe logo)
// ============================================================================
class _DesignSystemCatalog extends StatelessWidget {
  const _DesignSystemCatalog({
    required this.viewState,
    required this.onTriggerCallback,
  });

  final PreviewViewState viewState;
  final ValueChanged<String> onTriggerCallback;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (viewState == PreviewViewState.offline) ...[
          OfflineStatusBanner(
            onRetry: () => onTriggerCallback('Menghubungkan ulang...'),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        const _SectionHeader(
          title: '1. WeCafe Blush-Rose Palette',
          subtitle: 'Blush #FDEAEB bg, Blush Card #FDE0E5 / #FFB9C5, CTA #FFA8B8, Rose #E85D75',
        ),
        const SizedBox(height: AppSpacing.md),
        const Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _ColorSwatchCard(
              label: 'Blush Bg',
              hex: '#FDEAEB',
              color: AppColors.blushBg,
            ),
            _ColorSwatchCard(
              label: 'Blush Card',
              hex: '#FDE0E5',
              color: AppColors.blushCard,
            ),
            _ColorSwatchCard(
              label: 'Inner Pink',
              hex: '#FFB9C5',
              color: AppColors.blushCardStrong,
            ),
            _ColorSwatchCard(
              label: 'CTA Pink',
              hex: '#FFA8B8',
              color: AppColors.ctaPink,
            ),
            _ColorSwatchCard(
              label: 'Rose Dark',
              hex: '#E85D75',
              color: AppColors.rosePrimaryDark,
              lightText: true,
            ),
            _ColorSwatchCard(
              label: 'Kitchen Done',
              hex: '#1F9D68',
              color: AppColors.kitchenDone,
              lightText: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const _SectionHeader(
          title: '2. Order Status Badges (4 Lifecycle States)',
          subtitle: 'pending (Orange), preparing (Blue), served (Indigo), paid (Green)',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Standard', style: textTheme.labelMedium),
                const SizedBox(height: AppSpacing.sm),
                const Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    StatusBadge(status: 'pending'),
                    StatusBadge(status: 'preparing'),
                    StatusBadge(status: 'served'),
                    StatusBadge(status: 'paid'),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Compact', style: textTheme.labelMedium),
                const SizedBox(height: AppSpacing.sm),
                const Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    StatusBadge(status: 'pending', compact: true),
                    StatusBadge(status: 'preparing', compact: true),
                    StatusBadge(status: 'served', compact: true),
                    StatusBadge(status: 'paid', compact: true),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const _SectionHeader(
          title: '3. CurrencyText & Pill Controls',
          subtitle:
              'Tabular Rupiah formatting, CTA pills, and grey pill inputs',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Your Bill Total', style: textTheme.titleMedium),
                    CurrencyText(
                      105000,
                      symbol: 'Rp.',
                      style: textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton.icon(
                  onPressed: () => onTriggerCallback('Order here'),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Order here (CTA Pink)'),
                ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton(
                  onPressed: () => onTriggerCallback('Confirm'),
                  child: const Text('Confirm (Rose Dark)'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () =>
                      onTriggerCallback("Haven't Got a table yet?"),
                  child: const Text("Haven't Got a table yet?"),
                ),
                const SizedBox(height: AppSpacing.md),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: 'email@contoh.com',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _SectionHeader(
          title: '4. Live State Preview (${viewState.label})',
          subtitle: 'Responds directly to the state chips',
        ),
        const SizedBox(height: AppSpacing.md),
        _buildLiveStatePreview(viewState),
      ],
    );
  }

  Widget _buildLiveStatePreview(PreviewViewState state) {
    switch (state) {
      case PreviewViewState.loading:
        return const Column(
          children: [
            MenuGridSkeleton(itemCount: 2),
            SizedBox(height: AppSpacing.md),
            OrderCardSkeleton(),
          ],
        );
      case PreviewViewState.empty:
        return EmptyErrorView.empty(
          title: 'Keranjang Masih Kosong',
          message: 'Pilih menu favorit Anda terlebih dahulu sebelum checkout.',
          icon: Icons.shopping_bag_outlined,
          actionLabel: 'Lihat Menu',
          onAction: () => onTriggerCallback('Membuka menu'),
        );
      case PreviewViewState.error:
        return EmptyErrorView.error(
          title: 'Gagal Memuat Data',
          message: 'Terjadi gangguan jaringan saat mengambil daftar menu.',
          onAction: () => onTriggerCallback('Memuat ulang...'),
        );
      case PreviewViewState.offline:
      case PreviewViewState.normal:
        return Column(
          children: [
            const OrderCardSkeleton(),
            const SizedBox(height: AppSpacing.md),
            EmptyErrorView.offline(
              compact: true,
              onAction: () => onTriggerCallback('Memeriksa koneksi...'),
            ),
          ],
        );
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(subtitle, style: textTheme.bodySmall),
      ],
    );
  }
}

class _ColorSwatchCard extends StatelessWidget {
  const _ColorSwatchCard({
    required this.label,
    required this.hex,
    required this.color,
    this.lightText = false,
  });

  final String label;
  final String hex;
  final Color color;
  final bool lightText;

  @override
  Widget build(BuildContext context) {
    final fg = lightText ? AppColors.white : AppColors.roseAccentText;
    return Container(
      width: 108,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hex,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: fg.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
