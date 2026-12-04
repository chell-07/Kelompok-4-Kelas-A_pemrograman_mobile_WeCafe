import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/advance_dart.dart';
import '../core/models/cafe_account.dart';
import '../core/models/cafe_table_model.dart';
import '../core/models/order_item_model.dart';
import '../core/models/order_model.dart';
import '../core/models/table_qr_payload.dart';
import '../core/providers/backend_providers.dart';
import '../core/repositories/cafe_auth_repository.dart';
import '../core/repositories/cafe_repository.dart';
import 'app_theme.dart';
import 'preview/customer_preview_views.dart';
import 'preview/preview_models.dart';
import 'preview/shared_preview_widgets.dart';
import 'preview/staff_preview_views.dart';
import 'preview/table_qr_generator_preview.dart';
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
  int? _selectedTableId;
  int? _tableNumber;
  bool _isSelectingTable = false;
  String? _loggedInEmail;
  String _selectedCategory = PreviewDummyData.categories.first;
  String _searchQuery = '';
  List<PreviewCartItem> _cart = <PreviewCartItem>[];
  String _selectedPaymentMethod = 'Qris';
  bool _isSubmittingOrder = false;
  bool _isNavigatingBack = false;
  final Set<String> _notifiedPaymentOrderIds = <String>{};
  final List<PreviewOrderModel> _previewOrders = List<PreviewOrderModel>.from(
    PreviewDummyData.orders,
  );
  late String _activeCustomerOrderId = PreviewDummyData.orders.first.id;
  String _activeCashierOrderId = '';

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

  void _showFeedback(String message) {
    if (!mounted) return;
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

  void _navigateTo(PreviewScreenTarget target, {bool isBack = false}) {
    if (_selectedTarget == target) return;
    _isNavigatingBack = isBack;
    setState(() => _selectedTarget = target);
  }

  void _openOrderHistory() {
    _navigateTo(PreviewScreenTarget.orderHistory);
  }

  void _hapticFeedback({bool strong = false}) {
    final isMobile =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (!kIsWeb && isMobile) {
      unawaited(
        strong
            ? HapticFeedback.mediumImpact()
            : HapticFeedback.selectionClick(),
      );
    }
  }

  PreviewScreenTarget? _backTarget() => switch (_selectedTarget) {
    PreviewScreenTarget.splash => null,
    PreviewScreenTarget.qrEntry => PreviewScreenTarget.splash,
    PreviewScreenTarget.auth => PreviewScreenTarget.qrEntry,
    PreviewScreenTarget.landing => PreviewScreenTarget.qrEntry,
    PreviewScreenTarget.tableQrGenerator => PreviewScreenTarget.adminDashboard,
    PreviewScreenTarget.menuCatalog => PreviewScreenTarget.landing,
    PreviewScreenTarget.cartSheet => PreviewScreenTarget.menuCatalog,
    PreviewScreenTarget.payment => PreviewScreenTarget.cartSheet,
    PreviewScreenTarget.orderStatus => PreviewScreenTarget.landing,
    PreviewScreenTarget.orderHistory => PreviewScreenTarget.landing,
    PreviewScreenTarget.cashierOrderDetail ||
    PreviewScreenTarget.cashierDailyTotal =>
      PreviewScreenTarget.cashierDashboard,
    PreviewScreenTarget.adminDashboard ||
    PreviewScreenTarget.cashierDashboard ||
    PreviewScreenTarget.kitchenDashboard => PreviewScreenTarget.qrEntry,
    PreviewScreenTarget.designSystem => PreviewScreenTarget.splash,
  };

  void _handleCustomerOrderHistoryChanged(
    AsyncValue<List<CustomerOrderHistoryEntry>>? previous,
    AsyncValue<List<CustomerOrderHistoryEntry>> next,
  ) {
    final previousOrders = previous?.asData?.value;
    final currentOrders = next.asData?.value;
    if (previousOrders == null || currentOrders == null) return;

    for (final entry in currentOrders) {
      if (!entry.order.isPaid ||
          _notifiedPaymentOrderIds.contains(entry.order.id)) {
        continue;
      }
      final previousEntry = previousOrders
          .where((candidate) => candidate.order.id == entry.order.id)
          .firstOrNull;
      if (previousEntry != null && !previousEntry.order.isPaid) {
        _notifiedPaymentOrderIds.add(entry.order.id);
        _showPaymentVerified(entry.order.id);
        return;
      }
    }
  }

  void _showPaymentVerified(String orderId) {
    _hapticFeedback(strong: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Tutup verifikasi pembayaran',
        barrierColor: Colors.black.withValues(alpha: 0.42),
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (dialogContext, _, _) => Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.sizeOf(dialogContext).width * 0.86,
              constraints: const BoxConstraints(maxWidth: 360),
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: AppColors.blushBorder),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.rosePrimaryDark.withValues(alpha: 0.18),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: const BoxDecoration(
                      color: AppColors.statusPaidBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_rounded,
                      color: AppColors.kitchenDone,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Pembayaran Terverifikasi',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.rosePrimaryDark,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Pesanan #${orderId.substring(0, orderId.length < 8 ? orderId.length : 8)} '
                    'telah dikonfirmasi oleh kasir.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Mengerti'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      );
    });
  }

  PreviewOrderModel _toPreviewOrder(CustomerOrderHistoryEntry entry) {
    return _toPreviewOrderData(entry.order, entry.tableNumber);
  }

  PreviewOrderModel _toPreviewStaffOrder(StaffOrderEntry entry) {
    return _toPreviewOrderData(entry.order, entry.tableNumber);
  }

  PreviewOrderModel _toPreviewOrderData(OrderModel order, int? tableNumber) {
    return PreviewOrderModel(
      id: order.id,
      tableNumber: tableNumber ?? 0,
      status: order.status.name,
      totalPrice: order.totalPrice,
      createdAtLabel: _formatOrderDate(order.createdAt),
      paymentMethod: order.paymentMethod,
      isPaid: order.isPaid,
      kitchenCompleted: order.kitchenCompleted,
      paidAtLabel: order.paidAt == null
          ? null
          : _formatOrderDate(order.paidAt!),
      items: order.items
          .map(
            (item) => PreviewOrderItem(
              id: item.id,
              menuName: item.menuName,
              quantity: item.quantity,
              price: item.menu?.price ?? 0,
              notes: item.notes ?? '',
              isKitchenDone: item.isKitchenDone,
            ),
          )
          .toList(growable: false),
    );
  }

  String _formatOrderDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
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
      UserRole.admin => PreviewUserRole.admin,
      UserRole.cashier => PreviewUserRole.cashier,
      UserRole.kitchen => PreviewUserRole.kitchen,
    };
    _isNavigatingBack = false;
    setState(() {
      _activeRole = role;
      _loggedInEmail = account.email;
      switch (role) {
        case PreviewUserRole.admin:
          _selectedTarget = PreviewScreenTarget.adminDashboard;
        case PreviewUserRole.kitchen:
          _selectedTarget = PreviewScreenTarget.kitchenDashboard;
        case PreviewUserRole.cashier:
          _selectedTarget = PreviewScreenTarget.cashierDashboard;
        case PreviewUserRole.customer:
          _selectedTarget = PreviewScreenTarget.landing;
      }
    });

    switch (role) {
      case PreviewUserRole.admin:
        _showFeedback('Selamat datang di Admin Mode');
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
    _isNavigatingBack = false;
    setState(() {
      _activeRole = PreviewUserRole.customer;
      _loggedInEmail = null;
      _selectedTarget = PreviewScreenTarget.qrEntry;
    });
    _showFeedback('Berhasil keluar');
  }

  void _setTableAndEnterDashboard(TableQrPayload table) {
    _isNavigatingBack = false;
    setState(() {
      _activeRole = PreviewUserRole.customer;
      _tableNumber = table.tableNumber;
      _selectedTableId = table.tableId;
      _isSelectingTable = false;
      _selectedTarget = PreviewScreenTarget.landing;
    });
    _showFeedback(
      'Meja #${table.tableNumber.toString().padLeft(2, '0')} dipilih',
    );
  }

  void _enterWithoutTable() {
    _isNavigatingBack = false;
    setState(() {
      _activeRole = PreviewUserRole.customer;
      _tableNumber = null;
      _selectedTableId = null;
      _isSelectingTable = false;
      _selectedTarget = PreviewScreenTarget.landing;
    });
  }

  void _beginTableSelection() {
    if (ref.read(supabaseClientProvider).auth.currentUser == null) {
      _showFeedback('Masuk dengan akun pelanggan sebelum memilih meja.');
      _navigateTo(PreviewScreenTarget.auth);
      return;
    }
    _isNavigatingBack = false;
    setState(() {
      _isSelectingTable = true;
      _selectedTarget = PreviewScreenTarget.menuCatalog;
    });
  }

  void _selectCustomerTable(CafeTableModel table) {
    _isNavigatingBack = false;
    setState(() {
      _selectedTableId = table.id;
      _tableNumber = table.tableNumber;
      _isSelectingTable = false;
      _selectedTarget = PreviewScreenTarget.menuCatalog;
    });
  }

  void _handleOrderHerePressed() {
    if (ref.read(supabaseClientProvider).auth.currentUser == null ||
        _selectedTableId == null ||
        _tableNumber == null) {
      _beginTableSelection();
      return;
    }

    unawaited(_openScannedTableMenu());
  }

  Future<void> _openScannedTableMenu() async {
    final tableId = _selectedTableId;
    final tableNumber = _tableNumber;
    if (tableId == null || tableNumber == null) return;

    try {
      final availableTableId = await ref
          .read(cafeRepositoryProvider)
          .fetchAvailableTableId(tableNumber: tableNumber);
      if (availableTableId != tableId) {
        throw TableUnavailableException(tableNumber);
      }
      if (!mounted) return;
      _isNavigatingBack = false;
      setState(() {
        _isSelectingTable = false;
        _selectedTarget = PreviewScreenTarget.menuCatalog;
      });
    } on TableUnavailableException catch (error) {
      if (mounted) {
        _isNavigatingBack = false;
        setState(() {
          _selectedTableId = null;
          _isSelectingTable = true;
          _selectedTarget = PreviewScreenTarget.menuCatalog;
        });
      }
      _showFeedback(error.toString());
    } on PostgrestException catch (error) {
      _showFeedback('Gagal memeriksa meja: ${error.message}');
    } on ClientException {
      _showFeedback('Gagal memeriksa meja: periksa koneksi internet.');
    } on TimeoutException {
      _showFeedback('Gagal memeriksa meja: server tidak merespons.');
    }
  }

  void _updateCartQuantity(PreviewMenuItem menu, int delta) {
    if (delta != 0) _hapticFeedback();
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
    if (_selectedTableId == null) {
      _showFeedback('Pilih meja yang tersedia terlebih dahulu.');
      _beginTableSelection();
      return;
    }
    final method = await showWeCafePaymentMethodDialog(context);
    if (method != null && mounted) {
      _isNavigatingBack = false;
      setState(() {
        _selectedPaymentMethod = method;
        _selectedTarget = PreviewScreenTarget.payment;
      });
    }
  }

  Future<void> _confirmCustomerPayment() async {
    if (_cart.isEmpty) {
      _showFeedback('Keranjang kosong.');
      return;
    }
    if (ref.read(supabaseClientProvider).auth.currentUser == null) {
      _showFeedback('Masuk dengan akun pelanggan untuk mengirim pesanan.');
      _navigateTo(PreviewScreenTarget.auth);
      return;
    }

    final tableNumber = _tableNumber;
    final selectedTableId = _selectedTableId;
    if (tableNumber == null || selectedTableId == null) {
      _showFeedback('Pilih meja yang tersedia sebelum mengirim pesanan.');
      _beginTableSelection();
      return;
    }
    if (_isSubmittingOrder) return;

    setState(() => _isSubmittingOrder = true);
    try {
      final repository = ref.read(cafeRepositoryProvider);
      final tableId = await repository.fetchAvailableTableId(
        tableNumber: tableNumber,
      );
      if (tableId != selectedTableId) {
        throw TableUnavailableException(tableNumber);
      }
      final order = await repository.placeOrder(
        tableId: tableId,
        totalPrice: _cartTotalPrice,
        items: _cart
            .map(
              (item) => OrderLineDraft(
                menuId: item.menu.id,
                quantity: item.quantity,
                notes: item.notes,
              ),
            )
            .toList(growable: false),
      );
      _finishCustomerOrder(order.id, tableNumber: tableNumber);
    } on OrderRefreshException catch (error) {
      _finishCustomerOrder(
        error.orderId,
        tableNumber: tableNumber,
        detailsNeedRefresh: true,
      );
    } on TableUnavailableException catch (error) {
      if (mounted) {
        _isNavigatingBack = false;
        setState(() {
          _selectedTableId = null;
          _isSelectingTable = true;
          _selectedTarget = PreviewScreenTarget.menuCatalog;
        });
      }
      _showFeedback(error.toString());
    } on PostgrestException catch (error) {
      _showFeedback('Gagal mengirim pesanan: ${error.message}');
    } on ClientException {
      _showFeedback('Gagal mengirim pesanan: periksa koneksi internet.');
    } on TimeoutException {
      _showFeedback('Gagal mengirim pesanan: server tidak merespons.');
    } on StateError catch (error) {
      _showFeedback('Gagal mengirim pesanan: ${error.message}');
    } on ArgumentError catch (error) {
      _showFeedback('Gagal mengirim pesanan: ${error.message}');
    } finally {
      if (mounted && _isSubmittingOrder) {
        setState(() => _isSubmittingOrder = false);
      }
    }
  }

  void _finishCustomerOrder(
    String orderId, {
    required int tableNumber,
    bool detailsNeedRefresh = false,
  }) {
    if (!mounted) return;
    _isNavigatingBack = false;
    setState(() {
      _activeCustomerOrderId = orderId;
      _cart = <PreviewCartItem>[];
      _isSubmittingOrder = false;
      _selectedTarget = PreviewScreenTarget.orderStatus;
    });
    final tableLabel = tableNumber.toString().padLeft(2, '0');
    _showFeedback(
      detailsNeedRefresh
          ? 'Pesanan Meja #$tableLabel tersimpan, tetapi detail belum dapat dimuat. Periksa riwayat pesanan.'
          : 'Pesanan Meja #$tableLabel berhasil dikirim ke kasir.',
    );
  }

  Future<void> _saveCashierPaymentStatus(String orderId, bool isPaid) {
    return _runStaffAction(
      failureMessage: 'Gagal memperbarui status pembayaran',
      action: () => ref
          .read(cafeRepositoryProvider)
          .setOrderPaid(orderId: orderId, isPaid: isPaid),
      successMessage: isPaid
          ? 'Pembayaran lunas • Pesanan diteruskan ke Dapur'
          : 'Status diperbarui: Belum Dibayar',
      onSuccess: () => setState(
        () => _selectedTarget = PreviewScreenTarget.cashierDashboard,
      ),
    );
  }

  Future<void> _setKitchenItemDone(String orderId, String itemId, bool isDone) {
    return _runStaffAction(
      failureMessage: 'Gagal memperbarui progres item',
      action: () => ref
          .read(cafeRepositoryProvider)
          .setKitchenItemDone(orderId: orderId, itemId: itemId, isDone: isDone),
    );
  }

  Future<void> _confirmKitchenFinish(String orderId) {
    return _runStaffAction(
      failureMessage: 'Gagal menyelesaikan pesanan',
      action: () =>
          ref.read(cafeRepositoryProvider).completeKitchenOrder(orderId),
      successMessage: 'Pesanan selesai dimasak dan siap disajikan',
    );
  }

  Future<void> _runStaffAction({
    required String failureMessage,
    required Future<void> Function() action,
    String? successMessage,
    VoidCallback? onSuccess,
  }) async {
    try {
      await action();
      if (!mounted) return;
      if (onSuccess != null) _isNavigatingBack = false;
      onSuccess?.call();
      if (successMessage != null) _showFeedback(successMessage);
    } on PostgrestException catch (error) {
      _showFeedback('$failureMessage: ${error.message}');
    } on ClientException {
      _showFeedback('$failureMessage: periksa koneksi internet.');
    } on TimeoutException {
      _showFeedback('$failureMessage: server tidak merespons.');
    } on StateError catch (error) {
      _showFeedback('$failureMessage: ${error.message}');
    }
  }

  Widget _buildCustomerOrderHistoryScreen({required bool isOffline}) {
    final userId = ref.read(supabaseClientProvider).auth.currentUser?.id;
    if (userId == null) {
      return CustomerOrderHistoryPreview(
        tableNumber: _tableNumber,
        orders: const [],
        isLoading: false,
        errorMessage: 'Silakan masuk untuk melihat riwayat pesanan.',
        isOffline: isOffline,
        onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
        onBack: () => _navigateTo(PreviewScreenTarget.landing, isBack: true),
        onSelectOrder: _openCustomerOrder,
        onRefresh: () async {},
        onRetryOffline: () =>
            setState(() => _selectedState = PreviewViewState.normal),
        onLongPressLogo: _openHiddenPreviewTools,
      );
    }

    final provider = customerOrderHistoryProvider(userId);
    final history = ref.watch(provider);

    return history.when(
      data: (entries) => CustomerOrderHistoryPreview(
        tableNumber: _tableNumber,
        orders: entries.map(_toPreviewOrder).toList(growable: false),
        isLoading: false,
        errorMessage: null,
        isOffline: isOffline,
        onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
        onBack: () => _navigateTo(PreviewScreenTarget.landing, isBack: true),
        onSelectOrder: _openCustomerOrder,
        onRefresh: () async => ref.invalidate(provider),
        onRetryOffline: () {
          setState(() => _selectedState = PreviewViewState.normal);
          ref.invalidate(provider);
        },
        onLongPressLogo: _openHiddenPreviewTools,
      ),
      error: (error, _) => CustomerOrderHistoryPreview(
        tableNumber: _tableNumber,
        orders: const [],
        isLoading: false,
        errorMessage: _streamErrorMessage(error),
        isOffline: isOffline,
        onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
        onBack: () => _navigateTo(PreviewScreenTarget.landing, isBack: true),
        onSelectOrder: _openCustomerOrder,
        onRefresh: () async => ref.invalidate(provider),
        onRetryOffline: () {
          setState(() => _selectedState = PreviewViewState.normal);
          ref.invalidate(provider);
        },
        onLongPressLogo: _openHiddenPreviewTools,
      ),
      loading: () => CustomerOrderHistoryPreview(
        tableNumber: _tableNumber,
        orders: const [],
        isLoading: true,
        errorMessage: null,
        isOffline: isOffline,
        onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
        onBack: () => _navigateTo(PreviewScreenTarget.landing, isBack: true),
        onSelectOrder: _openCustomerOrder,
        onRefresh: () async => ref.invalidate(provider),
        onRetryOffline: () {
          setState(() => _selectedState = PreviewViewState.normal);
          ref.invalidate(provider);
        },
        onLongPressLogo: _openHiddenPreviewTools,
      ),
    );
  }

  Widget _buildCustomerMenuCatalog({required bool isOffline}) {
    final provider = cafeTablesProvider;
    final tablesState = ref.watch(provider);
    return tablesState.when(
      data: (tables) {
        CafeTableModel? selectedTable;
        for (final table in tables) {
          if (table.id == _selectedTableId) {
            selectedTable = table;
            break;
          }
        }

        final selectedTableAvailable =
            selectedTable?.status == CafeTableStatus.available;
        if (_isSelectingTable || !selectedTableAvailable) {
          final notice = _selectedTableId != null
              ? 'Meja yang dipilih sudah terisi atau tidak tersedia. Pilih meja lain.'
              : null;
          return TableSelectionPreview(
            tables: tables,
            selectedTableId: _selectedTableId,
            isOffline: isOffline,
            notice: notice,
            onSelectTable: _selectCustomerTable,
            onBack: () =>
                _navigateTo(PreviewScreenTarget.landing, isBack: true),
            onRetryOffline: () {
              setState(() => _selectedState = PreviewViewState.normal);
              ref.invalidate(provider);
            },
            onLongPressLogo: _openHiddenPreviewTools,
          );
        }
        return _buildAvailableMenuCatalog(
          isOffline: isOffline,
          tableNumber: selectedTable!.tableNumber,
        );
      },
      error: (error, _) => _StatePreviewWrapper(
        target: PreviewScreenTarget.menuCatalog,
        tableNumber: _tableNumber,
        onTapTable: _beginTableSelection,
        onLongPressLogo: _openHiddenPreviewTools,
        child: EmptyErrorView.error(
          title: 'Gagal memuat status meja',
          message: _streamErrorMessage(error),
          onAction: () => ref.invalidate(provider),
        ),
      ),
      loading: () => _StatePreviewWrapper(
        target: PreviewScreenTarget.menuCatalog,
        tableNumber: _tableNumber,
        onTapTable: _beginTableSelection,
        onLongPressLogo: _openHiddenPreviewTools,
        child: const OrderListSkeleton(itemCount: 3),
      ),
    );
  }

  Widget _buildAvailableMenuCatalog({
    required bool isOffline,
    required int tableNumber,
  }) {
    final provider = availableMenusProvider;
    final menusState = ref.watch(provider);
    return menusState.when(
      data: (items) {
        final menus = items
            .map(
              (item) => PreviewMenuItem(
                id: item.id,
                name: item.name,
                category: item.category,
                price: item.price,
                imageUrl: item.imageUrl ?? '',
              ),
            )
            .toList(growable: false);
        if (menus.isEmpty) {
          return _StatePreviewWrapper(
            target: PreviewScreenTarget.menuCatalog,
            tableNumber: _tableNumber,
            onTapTable: _beginTableSelection,
            onLongPressLogo: _openHiddenPreviewTools,
            child: EmptyErrorView.empty(
              title: 'Menu belum tersedia',
              message: 'Belum ada menu aktif yang dapat dipesan.',
              icon: Icons.restaurant_menu_rounded,
              actionLabel: 'Muat ulang',
              onAction: () => ref.invalidate(provider),
            ),
          );
        }

        final categories = menus.map((menu) => menu.category).toSet().toList()
          ..sort();
        final selectedCategory = categories.contains(_selectedCategory)
            ? _selectedCategory
            : categories.first;
        return MenuCatalogPreview(
          tableNumber: tableNumber,
          categories: categories,
          selectedCategory: selectedCategory,
          searchQuery: _searchQuery,
          menus: menus,
          cart: _cart,
          cartTotalCount: _cartTotalCount,
          cartTotalPrice: _cartTotalPrice,
          isOffline: isOffline,
          onTapTableBadge: _beginTableSelection,
          onOpenInfo: () => _navigateTo(PreviewScreenTarget.landing),
          onOpenHistory: _openOrderHistory,
          onSelectCategory: (category) =>
              setState(() => _selectedCategory = category),
          onSearchChanged: (query) => setState(() => _searchQuery = query),
          onUpdateQuantity: _updateCartQuantity,
          onOpenCart: () => _navigateTo(PreviewScreenTarget.cartSheet),
          onRetryOffline: () {
            setState(() => _selectedState = PreviewViewState.normal);
            ref.invalidate(provider);
          },
          onLongPressLogo: _openHiddenPreviewTools,
        );
      },
      error: (error, _) => _StatePreviewWrapper(
        target: PreviewScreenTarget.menuCatalog,
        tableNumber: _tableNumber,
        onTapTable: _beginTableSelection,
        onLongPressLogo: _openHiddenPreviewTools,
        child: EmptyErrorView.error(
          title: 'Gagal memuat menu',
          message: _streamErrorMessage(error),
          onAction: () => ref.invalidate(provider),
        ),
      ),
      loading: () => _StatePreviewWrapper(
        target: PreviewScreenTarget.menuCatalog,
        tableNumber: _tableNumber,
        onTapTable: _beginTableSelection,
        onLongPressLogo: _openHiddenPreviewTools,
        child: const MenuGridSkeleton(itemCount: 4),
      ),
    );
  }

  void _openCustomerOrder(String orderId) {
    _isNavigatingBack = false;
    setState(() {
      _activeCustomerOrderId = orderId;
      _selectedTarget = PreviewScreenTarget.orderStatus;
    });
  }

  Widget _buildCustomerOrderStatus({required bool isOffline}) {
    final previewOrder = _previewOrderById(_activeCustomerOrderId);
    final userId = ref.read(supabaseClientProvider).auth.currentUser?.id;
    if (userId == null) {
      return previewOrder == null
          ? _buildMissingCustomerOrder()
          : _customerOrderStatusView(previewOrder, isOffline);
    }

    final history = ref.watch(customerOrderHistoryProvider(userId));
    return history.when(
      data: (entries) {
        for (final entry in entries) {
          if (entry.order.id == _activeCustomerOrderId) {
            return _customerOrderStatusView(_toPreviewOrder(entry), isOffline);
          }
        }
        return previewOrder == null
            ? _buildMissingCustomerOrder()
            : _customerOrderStatusView(previewOrder, isOffline);
      },
      error: (error, _) => previewOrder == null
          ? _buildCustomerOrderStatusError(error)
          : _customerOrderStatusView(previewOrder, isOffline),
      loading: () => previewOrder == null
          ? _StatePreviewWrapper(
              target: PreviewScreenTarget.orderStatus,
              tableNumber: _tableNumber,
              onTapTable: () => _navigateTo(PreviewScreenTarget.qrEntry),
              onLongPressLogo: _openHiddenPreviewTools,
              child: const OrderListSkeleton(itemCount: 1),
            )
          : _customerOrderStatusView(previewOrder, isOffline),
    );
  }

  Widget _customerOrderStatusView(PreviewOrderModel order, bool isOffline) {
    return CustomerOrderStatusPreview(
      order: order,
      isOffline: isOffline,
      onTapTableBadge: () => _navigateTo(PreviewScreenTarget.qrEntry),
      onOrderMore: () => _navigateTo(PreviewScreenTarget.menuCatalog),
      onViewHistory: _openOrderHistory,
      onRetryOffline: () =>
          setState(() => _selectedState = PreviewViewState.normal),
      onLongPressLogo: _openHiddenPreviewTools,
    );
  }

  PreviewOrderModel? _previewOrderById(String orderId) {
    for (final order in _previewOrders) {
      if (order.id == orderId) return order;
    }
    return null;
  }

  Widget _buildMissingCustomerOrder() {
    return _StatePreviewWrapper(
      target: PreviewScreenTarget.orderStatus,
      tableNumber: _tableNumber,
      onTapTable: () => _navigateTo(PreviewScreenTarget.qrEntry),
      onLongPressLogo: _openHiddenPreviewTools,
      child: EmptyErrorView.empty(
        title: 'Pesanan tidak ditemukan',
        message: 'Pesanan ini tidak tersedia pada akun yang sedang masuk.',
        actionLabel: 'Buka Riwayat',
        onAction: _openOrderHistory,
      ),
    );
  }

  Widget _buildCustomerOrderStatusError(Object error) {
    return _StatePreviewWrapper(
      target: PreviewScreenTarget.orderStatus,
      tableNumber: _tableNumber,
      onTapTable: () => _navigateTo(PreviewScreenTarget.qrEntry),
      onLongPressLogo: _openHiddenPreviewTools,
      child: EmptyErrorView.error(
        title: 'Gagal memuat status pesanan',
        message: _streamErrorMessage(error),
        onAction: _openOrderHistory,
      ),
    );
  }

  Widget _buildStaffRoute({
    required PreviewScreenTarget target,
    required bool isOffline,
  }) {
    final userId = ref.read(supabaseClientProvider).auth.currentUser?.id;
    if (userId == null) {
      return _staffStateWrapper(
        target: target,
        child: EmptyErrorView.error(
          title: 'Sesi staf tidak ditemukan',
          message: 'Silakan masuk kembali dengan akun staf.',
          onAction: () => _navigateTo(PreviewScreenTarget.auth),
        ),
      );
    }

    if (target == PreviewScreenTarget.tableQrGenerator) {
      if (_activeRole != PreviewUserRole.admin) {
        return _staffStateWrapper(
          target: target,
          child: EmptyErrorView.error(
            title: 'Akses ditolak',
            message: 'Generator QR meja hanya tersedia untuk admin.',
            onAction: () =>
                _navigateTo(PreviewScreenTarget.adminDashboard, isBack: true),
          ),
        );
      }

      return ref
          .watch(cafeTablesProvider)
          .when(
            data: (tables) => TableQrGeneratorPreview(
              tables: tables,
              isOffline: isOffline,
              onBack: () =>
                  _navigateTo(PreviewScreenTarget.adminDashboard, isBack: true),
              onRetry: () => ref.invalidate(cafeTablesProvider),
              onLongPressLogo: _openHiddenPreviewTools,
            ),
            error: (error, _) => _staffStateWrapper(
              target: target,
              child: EmptyErrorView.error(
                title: 'Gagal memuat data meja',
                message: _streamErrorMessage(error),
                onAction: () => ref.invalidate(cafeTablesProvider),
              ),
            ),
            loading: () => _staffStateWrapper(
              target: target,
              child: const OrderListSkeleton(itemCount: 3),
            ),
          );
    }

    final provider = staffOrdersProvider(userId);
    final tablesState = ref.watch(cafeTablesProvider);
    return ref
        .watch(provider)
        .when(
          data: (entries) => _withTableStatusStrip(
            tablesState,
            _buildStaffWorkspace(
              target: target,
              userId: userId,
              isOffline: isOffline,
              orders: entries.map(_toPreviewStaffOrder).toList(growable: false),
            ),
          ),
          error: (error, _) => _staffStateWrapper(
            target: target,
            child: EmptyErrorView.error(
              title: 'Gagal memuat antrean pesanan',
              message: _streamErrorMessage(error),
              onAction: () => ref.invalidate(provider),
            ),
          ),
          loading: () => _staffStateWrapper(
            target: target,
            child: _buildLoadingPlaceholder(target),
          ),
        );
  }

  Widget _withTableStatusStrip(
    AsyncValue<List<CafeTableModel>> tablesState,
    Widget workspace,
  ) {
    return Column(
      children: [
        _buildStaffTableStatusStrip(tablesState),
        Expanded(child: workspace),
      ],
    );
  }

  Widget _buildStaffTableStatusStrip(
    AsyncValue<List<CafeTableModel>> tablesState,
  ) {
    return tablesState.when(
      data: (tables) {
        final availableCount = tables
            .where((table) => table.status == CafeTableStatus.available)
            .length;
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          color: AppColors.blushCard,
          child: Row(
            children: [
              Text(
                'Meja $availableCount/${tables.length} tersedia',
                style: const TextStyle(
                  color: AppColors.rosePrimaryDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: tables.isEmpty
                    ? const Text(
                        'Belum ada data meja.',
                        style: TextStyle(color: AppColors.textSecondary),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: tables
                              .map((table) {
                                final isAvailable =
                                    table.status == CafeTableStatus.available;
                                final color = isAvailable
                                    ? Colors.green.shade700
                                    : AppColors.cameraAlertRed;
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    right: AppSpacing.xs,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.pill,
                                      ),
                                      border: Border.all(color: color),
                                    ),
                                    child: Text(
                                      '#${table.tableNumber.toString().padLeft(2, '0')} ${table.status.label}',
                                      style: TextStyle(
                                        color: color,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                );
                              })
                              .toList(growable: false),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
      error: (error, _) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        color: AppColors.blushCard,
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Status meja gagal dimuat: ${_streamErrorMessage(error)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.cameraAlertRed,
                  fontSize: 11,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Muat ulang status meja',
              visualDensity: VisualDensity.compact,
              onPressed: () => ref.invalidate(cafeTablesProvider),
              icon: const Icon(Icons.refresh_rounded, size: 18),
            ),
          ],
        ),
      ),
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.sm),
        child: LinearProgressIndicator(minHeight: 2),
      ),
    );
  }

  Widget _buildStaffWorkspace({
    required PreviewScreenTarget target,
    required String userId,
    required bool isOffline,
    required List<PreviewOrderModel> orders,
  }) {
    final isAdminView = _activeRole == PreviewUserRole.admin;
    void retry() {
      setState(() => _selectedState = PreviewViewState.normal);
      ref.invalidate(staffOrdersProvider(userId));
    }

    switch (target) {
      case PreviewScreenTarget.adminDashboard:
        return AdminDashboardPreview(
          orders: orders,
          isOffline: isOffline,
          onOpenCashier: () =>
              _navigateTo(PreviewScreenTarget.cashierDashboard),
          onOpenKitchen: () =>
              _navigateTo(PreviewScreenTarget.kitchenDashboard),
          onOpenTableQrGenerator: () =>
              _navigateTo(PreviewScreenTarget.tableQrGenerator),
          onLogout: _logoutToEntry,
          onRetryOffline: retry,
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.cashierDashboard:
        return CashierDashboardPreview(
          orders: orders,
          isOffline: isOffline,
          onSelectOrder: (orderId) {
            _isNavigatingBack = false;
            setState(() {
              _activeCashierOrderId = orderId;
              _selectedTarget = PreviewScreenTarget.cashierOrderDetail;
            });
          },
          onOpenDailyTotal: () =>
              _navigateTo(PreviewScreenTarget.cashierDailyTotal),
          onLogout: isAdminView
              ? () => _navigateTo(PreviewScreenTarget.adminDashboard)
              : _logoutToEntry,
          onRetryOffline: retry,
          isAdminView: isAdminView,
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.cashierOrderDetail:
        final matchingOrder = orders.where(
          (order) => order.id == _activeCashierOrderId,
        );
        if (matchingOrder.isEmpty) {
          return _missingStaffOrder(target);
        }
        final order = matchingOrder.first;
        return CashierOrderDetailPreview(
          order: order,
          isOffline: isOffline,
          onSavePaymentStatus: (isPaid) =>
              unawaited(_saveCashierPaymentStatus(order.id, isPaid)),
          onBack: () =>
              _navigateTo(PreviewScreenTarget.cashierDashboard, isBack: true),
          onOpenDailyTotal: () =>
              _navigateTo(PreviewScreenTarget.cashierDailyTotal),
          onRetryOffline: retry,
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.cashierDailyTotal:
        return CashierDailyTotalPreview(
          orders: orders,
          isOffline: isOffline,
          onSelectOrder: (orderId) {
            _isNavigatingBack = false;
            setState(() {
              _activeCashierOrderId = orderId;
              _selectedTarget = PreviewScreenTarget.cashierOrderDetail;
            });
          },
          onBack: () =>
              _navigateTo(PreviewScreenTarget.cashierDashboard, isBack: true),
          onRetryOffline: retry,
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.kitchenDashboard:
        return KitchenDashboardPreview(
          orders: orders,
          isOffline: isOffline,
          onToggleKitchenItem: (orderId, itemId) {
            for (final order in orders) {
              if (order.id != orderId) continue;
              for (final item in order.items) {
                if (item.id == itemId) {
                  unawaited(
                    _setKitchenItemDone(orderId, itemId, !item.isKitchenDone),
                  );
                  return;
                }
              }
            }
          },
          onConfirmKitchenOrderFinish: (orderId) =>
              unawaited(_confirmKitchenFinish(orderId)),
          onLogout: isAdminView
              ? () => _navigateTo(PreviewScreenTarget.adminDashboard)
              : _logoutToEntry,
          onRetryOffline: retry,
          isAdminView: isAdminView,
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.tableQrGenerator:
        return const SizedBox.shrink();
      case PreviewScreenTarget.splash:
      case PreviewScreenTarget.qrEntry:
      case PreviewScreenTarget.auth:
      case PreviewScreenTarget.landing:
      case PreviewScreenTarget.menuCatalog:
      case PreviewScreenTarget.cartSheet:
      case PreviewScreenTarget.payment:
      case PreviewScreenTarget.orderStatus:
      case PreviewScreenTarget.orderHistory:
      case PreviewScreenTarget.designSystem:
        return const SizedBox.shrink();
    }
  }

  Widget _staffStateWrapper({
    required PreviewScreenTarget target,
    required Widget child,
  }) {
    return _StatePreviewWrapper(
      target: target,
      tableNumber: _tableNumber,
      onTapTable: () => _navigateTo(PreviewScreenTarget.qrEntry),
      onLongPressLogo: _openHiddenPreviewTools,
      child: child,
    );
  }

  Widget _missingStaffOrder(PreviewScreenTarget target) {
    return _staffStateWrapper(
      target: target,
      child: EmptyErrorView.empty(
        title: 'Pesanan tidak ditemukan',
        message: 'Pesanan ini mungkin sudah berubah atau dihapus.',
        actionLabel: 'Kembali ke Kasir',
        onAction: () => _navigateTo(PreviewScreenTarget.cashierDashboard),
      ),
    );
  }

  String _streamErrorMessage(Object error) {
    if (error is PostgrestException) {
      return 'Supabase: ${error.message}';
    }
    if (error is ClientException) {
      return 'Tidak dapat terhubung. Periksa koneksi internet.';
    }
    if (error is TimeoutException) {
      return 'Server tidak merespons. Coba muat ulang.';
    }
    if (error is FormatException) {
      return 'Data pesanan tidak valid: ${error.message}';
    }
    if (error is StateError) return error.message;
    return error.toString();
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
    final userId = ref.read(supabaseClientProvider).auth.currentUser?.id;
    if (userId != null) {
      ref.listen(
        customerOrderHistoryProvider(userId),
        _handleCustomerOrderHistoryChanged,
      );
    }

    return PopScope(
      canPop: _selectedTarget == PreviewScreenTarget.splash,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final target = _backTarget();
        if (target != null) _navigateTo(target, isBack: true);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          switchInCurve: Curves.easeInOutCubic,
          switchOutCurve: Curves.easeInOutCubic,
          transitionBuilder: (child, animation) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            );
            return SlideTransition(
              position: Tween<Offset>(
                begin: Offset(_isNavigatingBack ? 1 : -1, 0),
                end: Offset.zero,
              ).animate(curved),
              child: FadeTransition(opacity: curved, child: child),
            );
          },
          child: SafeArea(
            key: ValueKey<PreviewScreenTarget>(_selectedTarget),
            child: _buildCurrentScreen(),
          ),
        ),
      ),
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
              onBack: () =>
                  _navigateTo(PreviewScreenTarget.splash, isBack: true),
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
            _isNavigatingBack = true;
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
          onBackToEntry: () =>
              _navigateTo(PreviewScreenTarget.qrEntry, isBack: true),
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
          onOpenHistory: _openOrderHistory,
          onLogout: () => unawaited(_logoutToEntry()),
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
        return _buildCustomerMenuCatalog(isOffline: isOffline);
      case PreviewScreenTarget.cartSheet:
        return CartAndBillPreview(
          tableNumber: _tableNumber ?? 0,
          items: _cart,
          totalPrice: _cartTotalPrice,
          isOffline: isOffline,
          onTapTableBadge: _beginTableSelection,
          onBackToMenu: () =>
              _navigateTo(PreviewScreenTarget.menuCatalog, isBack: true),
          onUpdateQuantity: _updateCartQuantity,
          onUpdateNotes: _updateCartNotes,
          onPayNow: _handlePayNowPressed,
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.payment:
        return PaymentPreview(
          tableNumber: _tableNumber ?? 0,
          paymentMethod: _selectedPaymentMethod,
          totalPrice: _cartTotalPrice,
          itemCount: _cartTotalCount,
          isOffline: isOffline,
          isSubmitting: _isSubmittingOrder,
          onTapTableBadge: _beginTableSelection,
          onBackToCart: () =>
              _navigateTo(PreviewScreenTarget.cartSheet, isBack: true),
          onSwitchMethod: (method) =>
              setState(() => _selectedPaymentMethod = method),
          onConfirmPayment: _confirmCustomerPayment,
          onRetryOffline: () =>
              setState(() => _selectedState = PreviewViewState.normal),
          onLongPressLogo: _openHiddenPreviewTools,
        );
      case PreviewScreenTarget.orderStatus:
        return _buildCustomerOrderStatus(isOffline: isOffline);
      case PreviewScreenTarget.orderHistory:
        return _buildCustomerOrderHistoryScreen(isOffline: isOffline);
      case PreviewScreenTarget.adminDashboard:
        return _buildStaffRoute(target: _selectedTarget, isOffline: isOffline);
      case PreviewScreenTarget.tableQrGenerator:
        return _buildStaffRoute(target: _selectedTarget, isOffline: isOffline);
      case PreviewScreenTarget.cashierDashboard:
        return _buildStaffRoute(target: _selectedTarget, isOffline: isOffline);
      case PreviewScreenTarget.cashierOrderDetail:
        return _buildStaffRoute(target: _selectedTarget, isOffline: isOffline);
      case PreviewScreenTarget.cashierDailyTotal:
        return _buildStaffRoute(target: _selectedTarget, isOffline: isOffline);
      case PreviewScreenTarget.kitchenDashboard:
        return _buildStaffRoute(target: _selectedTarget, isOffline: isOffline);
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
      case PreviewScreenTarget.adminDashboard:
      case PreviewScreenTarget.tableQrGenerator:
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
      PreviewScreenTarget.adminDashboard => WeCafeHeaderBadgeMode.admin,
      PreviewScreenTarget.tableQrGenerator => WeCafeHeaderBadgeMode.admin,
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
