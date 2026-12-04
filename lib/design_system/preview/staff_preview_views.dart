import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../widgets/widgets.dart';
import 'preview_models.dart';
import 'shared_preview_widgets.dart';

class AdminDashboardPreview extends StatelessWidget {
  const AdminDashboardPreview({
    super.key,
    required this.orders,
    required this.isOffline,
    required this.onOpenCashier,
    required this.onOpenKitchen,
    required this.onOpenTableQrGenerator,
    required this.onLogout,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final List<PreviewOrderModel> orders;
  final bool isOffline;
  final VoidCallback onOpenCashier;
  final VoidCallback onOpenKitchen;
  final VoidCallback onOpenTableQrGenerator;
  final VoidCallback onLogout;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  @override
  Widget build(BuildContext context) {
    final pendingOrders = orders.where((order) => !order.isPaid).length;
    final kitchenQueue = orders
        .where((order) => order.isPaid && !order.kitchenCompleted)
        .length;
    final completedOrders = orders
        .where((order) => order.kitchenCompleted)
        .length;
    final metricWidth =
        (MediaQuery.sizeOf(context).width - AppSpacing.lg * 2 - AppSpacing.sm) /
        2;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WeCafeHeader(
            badgeMode: WeCafeHeaderBadgeMode.admin,
            onLongPressLogo: onLongPressLogo,
            trailingActions: [
              IconButton(
                onPressed: onLogout,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.rosePrimaryDark,
                  size: 21,
                ),
                tooltip: 'Keluar Admin Mode',
              ),
            ],
          ),
          if (isOffline) ...[
            const SizedBox(height: AppSpacing.sm),
            OfflineStatusBanner(onRetry: onRetryOffline),
          ],
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Ringkasan Operasional',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: AppColors.rosePrimaryDark,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Pantau alur pesanan dan buka ruang kerja tiap tim.',
            style: TextStyle(fontSize: 13, color: AppColors.slate600),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _AdminMetricCard(
                width: metricWidth,
                label: 'Menunggu Kasir',
                count: pendingOrders,
                icon: Icons.receipt_long_rounded,
              ),
              _AdminMetricCard(
                width: metricWidth,
                label: 'Antrean Dapur',
                count: kitchenQueue,
                icon: Icons.soup_kitchen_rounded,
              ),
              _AdminMetricCard(
                width: metricWidth,
                label: 'Pesanan Selesai',
                count: completedOrders,
                icon: Icons.task_alt_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Ruang Kerja',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: AppColors.rosePrimaryDark,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _AdminTeamCard(
            icon: Icons.point_of_sale_rounded,
            title: 'Kasir',
            subtitle: 'Verifikasi pembayaran dan lihat rekap harian.',
            countLabel: '$pendingOrders pesanan perlu diverifikasi',
            onTap: onOpenCashier,
          ),
          const SizedBox(height: AppSpacing.sm),
          _AdminTeamCard(
            icon: Icons.soup_kitchen_rounded,
            title: 'Kitchen',
            subtitle: 'Pantau antrean dan progres tiap item pesanan.',
            countLabel: '$kitchenQueue pesanan dalam antrean',
            onTap: onOpenKitchen,
          ),
          const SizedBox(height: AppSpacing.sm),
          _AdminTeamCard(
            icon: Icons.qr_code_2_rounded,
            title: 'QR Meja',
            subtitle: 'Buat dan ekspor QR untuk setiap meja.',
            countLabel: 'QR berisi ID dan nomor meja',
            onTap: onOpenTableQrGenerator,
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.blushCard,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'Alur layanan: pelanggan membuat pesanan -> kasir memverifikasi '
              'pembayaran -> kitchen menyiapkan pesanan -> pesanan ditandai '
              'selesai.',
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: AppColors.rosePrimaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminMetricCard extends StatelessWidget {
  const _AdminMetricCard({
    required this.width,
    required this.label,
    required this.count,
    required this.icon,
  });

  final double width;
  final String label;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.rosePrimaryDark),
          const SizedBox(height: AppSpacing.sm),
          Text(
            count.toString(),
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: AppColors.rosePrimaryDark,
            ),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.slate600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminTeamCard extends StatelessWidget {
  const _AdminTeamCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.countLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String countLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.blushCard,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.rosePrimaryDark),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.rosePrimaryDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.slate600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      countLabel,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.roseAccentText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: AppColors.rosePrimaryDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 1. Cashier Dashboard (`Cashier Mode.png` #1)
// ============================================================================
class CashierDashboardPreview extends StatelessWidget {
  const CashierDashboardPreview({
    super.key,
    required this.orders,
    required this.isOffline,
    required this.onSelectOrder,
    required this.onOpenDailyTotal,
    required this.onLogout,
    required this.onRetryOffline,
    this.isAdminView = false,
    this.onLongPressLogo,
  });

  final List<PreviewOrderModel> orders;
  final bool isOffline;
  final ValueChanged<String> onSelectOrder;
  final VoidCallback onOpenDailyTotal;
  final VoidCallback onLogout;
  final VoidCallback onRetryOffline;
  final bool isAdminView;
  final VoidCallback? onLongPressLogo;

  @override
  Widget build(BuildContext context) {
    final pendingOrders = orders.where((o) => !o.isPaid).toList();
    final paidOrdersCount = orders.where((o) => o.isPaid).length;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WeCafeHeader(
                  badgeMode: WeCafeHeaderBadgeMode.cashier,
                  onLongPressLogo: onLongPressLogo,
                  trailingActions: [
                    IconButton(
                      onPressed: onLogout,
                      icon: Icon(
                        isAdminView
                            ? Icons.arrow_back_rounded
                            : Icons.logout_rounded,
                        color: AppColors.rosePrimaryDark,
                        size: 21,
                      ),
                      tooltip: isAdminView
                          ? 'Kembali ke Admin Mode'
                          : 'Keluar Cashier Mode',
                    ),
                  ],
                ),
                if (isOffline) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OfflineStatusBanner(onRetry: onRetryOffline),
                ],
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Check The Order Please!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        '${pendingOrders.length} Menunggu • $paidOrdersCount Lunas',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.rosePrimaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: pendingOrders.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.lg,
                          ),
                          child: EmptyErrorView.empty(
                            compact: true,
                            title: 'Semua Pesanan Sudah Dibayar',
                            message:
                                'Cek rekap pemasukan hari ini pada tombol CHECK DAILY TOTAL di bawah.',
                            icon: Icons.check_circle_outline_rounded,
                            actionLabel: 'Buka Daily Total',
                            onAction: onOpenDailyTotal,
                          ),
                        )
                      : Column(
                          children: pendingOrders.map((order) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: InkWell(
                                onTap: () => onSelectOrder(order.id),
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.blushCard,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 82,
                                        child: Column(
                                          children: [
                                            const Text(
                                              'TABLE',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    AppColors.rosePrimaryDark,
                                              ),
                                            ),
                                            Text(
                                              order.paddedTable,
                                              style: const TextStyle(
                                                fontSize: 30,
                                                height: 1.05,
                                                fontWeight: FontWeight.w900,
                                                color:
                                                    AppColors.rosePrimaryDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.blushCardStrong,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        const Text(
                                                          'Total:',
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: AppColors
                                                                .rosePrimaryDark,
                                                          ),
                                                        ),
                                                        const SizedBox(width: 6),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 7,
                                                            vertical: 2,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: AppColors
                                                                .white
                                                                .withValues(
                                                              alpha: 0.72,
                                                            ),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              AppRadius.pill,
                                                            ),
                                                          ),
                                                          child: Text(
                                                            order.paymentMethod
                                                                .toUpperCase(),
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 9.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color: AppColors
                                                                  .roseAccentText,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 2),
                                                    CurrencyText(
                                                      order.totalPrice,
                                                      symbol: 'Rp. ',
                                                      style: const TextStyle(
                                                        fontSize: 15.5,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: AppColors
                                                            .rosePrimaryDark,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const Icon(
                                                Icons.chevron_right_rounded,
                                                color:
                                                    AppColors.rosePrimaryDark,
                                                size: 24,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          ),
        ),
        WeCafeBottomPillBar(
          child: ElevatedButton.icon(
            onPressed: onOpenDailyTotal,
            icon: const Icon(Icons.description_rounded, size: 19),
            label: const Text('CHECK DAILY TOTAL'),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 2. Cashier PayUp Detail (`Cashier Mode.png` #2, #3, #4)
// ============================================================================
class CashierOrderDetailPreview extends StatefulWidget {
  const CashierOrderDetailPreview({
    super.key,
    required this.order,
    required this.isOffline,
    required this.onSavePaymentStatus,
    required this.onBack,
    required this.onOpenDailyTotal,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final PreviewOrderModel order;
  final bool isOffline;
  final ValueChanged<bool> onSavePaymentStatus;
  final VoidCallback onBack;
  final VoidCallback onOpenDailyTotal;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  @override
  State<CashierOrderDetailPreview> createState() =>
      _CashierOrderDetailPreviewState();
}

class _CashierOrderDetailPreviewState extends State<CashierOrderDetailPreview> {
  late bool _draftIsPaid;

  @override
  void initState() {
    super.initState();
    _draftIsPaid = widget.order.isPaid;
  }

  @override
  void didUpdateWidget(covariant CashierOrderDetailPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order.id != widget.order.id ||
        oldWidget.order.isPaid != widget.order.isPaid) {
      _draftIsPaid = widget.order.isPaid;
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WeCafeHeader(
                  badgeMode: WeCafeHeaderBadgeMode.cashier,
                  onLongPressLogo: widget.onLongPressLogo,
                ),
                if (widget.isOffline) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OfflineStatusBanner(onRetry: widget.onRetryOffline),
                ],
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'PayUp',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.blushCard,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'TABLE ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.rosePrimaryDark,
                              ),
                            ),
                            Text(
                              order.paddedTable,
                              style: const TextStyle(
                                fontSize: 30,
                                height: 0.95,
                                fontWeight: FontWeight.w900,
                                color: AppColors.rosePrimaryDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _PinkInfoPill(
                          text:
                              'WAY TO PAY: ${order.paymentMethod.toUpperCase()}',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.blushCardStrong,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'THE BILL',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.rosePrimaryDark,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              ...order.items.map((item) {
                                final lineTotal = item.price * item.quantity;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            flex: 4,
                                            child: Text(
                                              item.menuName,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    AppColors.rosePrimaryDark,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 36,
                                            child: Text(
                                              '${item.quantity}pcs',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color:
                                                    AppColors.rosePrimaryDark,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              '*${CurrencyText.format(item.price, symbol: '')}',
                                              textAlign: TextAlign.right,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color:
                                                    AppColors.rosePrimaryDark,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: CurrencyText(
                                              lineTotal,
                                              symbol: 'Rp. ',
                                              textAlign: TextAlign.right,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    AppColors.rosePrimaryDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (item.notes.isNotEmpty)
                                        Text(
                                          'Note: ${item.notes}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontStyle: FontStyle.italic,
                                            color: AppColors.roseAccentText,
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              }),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: Divider(
                                  color: AppColors.cameraAlertRed,
                                  thickness: 1.5,
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'TOTAL',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.rosePrimaryDark,
                                    ),
                                  ),
                                  CurrencyText(
                                    order.totalPrice,
                                    symbol: 'Rp.',
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.rosePrimaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _PinkInfoPill(
                          text: order.isPaid
                              ? 'STATUS: DONE'
                              : 'STATUS: NOT PAY YET',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.blushCardStrong,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'UPDATE STATUS',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.rosePrimaryDark,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _StatusOptionChip(
                                    label: 'DONE',
                                    selected: _draftIsPaid,
                                    onTap: () =>
                                        setState(() => _draftIsPaid = true),
                                  ),
                                  _StatusOptionChip(
                                    label: 'NOT PAY YET',
                                    selected: !_draftIsPaid,
                                    onTap: () =>
                                        setState(() => _draftIsPaid = false),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextButton(
                                onPressed: () =>
                                    widget.onSavePaymentStatus(_draftIsPaid),
                                child: const Text(
                                  'SAVE',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.rosePrimaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.blushCardStrong,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              TextButton(
                                onPressed: widget.onBack,
                                child: const Text('BACK'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    widget.onSavePaymentStatus(_draftIsPaid),
                                child: const Text('SAVE'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        WeCafeBottomPillBar(
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.ctaPink,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: AppColors.rosePrimaryDark,
                  ),
                  tooltip: 'Kembali ke Daftar Meja',
                ),
                const SizedBox(width: AppSpacing.md),
                IconButton(
                  onPressed: widget.onOpenDailyTotal,
                  icon: const Icon(
                    Icons.description_rounded,
                    size: 20,
                    color: AppColors.rosePrimaryDark,
                  ),
                  tooltip: 'Check Daily Total',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PinkInfoPill extends StatelessWidget {
  const _PinkInfoPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.blushCardStrong,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w900,
          color: AppColors.rosePrimaryDark,
        ),
      ),
    );
  }
}

class _StatusOptionChip extends StatelessWidget {
  const _StatusOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.rosePrimaryDark : AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: AppColors.rosePrimaryDark,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: selected ? AppColors.white : AppColors.rosePrimaryDark,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 3. Cashier Daily Total / Fitur Lihat Cepat
// ============================================================================
class CashierDailyTotalPreview extends StatefulWidget {
  const CashierDailyTotalPreview({
    super.key,
    required this.orders,
    required this.isOffline,
    required this.onSelectOrder,
    required this.onBack,
    required this.onRetryOffline,
    this.onLongPressLogo,
  });

  final List<PreviewOrderModel> orders;
  final bool isOffline;
  final ValueChanged<String> onSelectOrder;
  final VoidCallback onBack;
  final VoidCallback onRetryOffline;
  final VoidCallback? onLongPressLogo;

  @override
  State<CashierDailyTotalPreview> createState() =>
      _CashierDailyTotalPreviewState();
}

class _CashierDailyTotalPreviewState extends State<CashierDailyTotalPreview> {
  String _filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final paidOrders = widget.orders.where((o) => o.isPaid).toList();
    final totalRevenue =
        paidOrders.fold<int>(0, (sum, o) => sum + o.totalPrice);
    final qrisRevenue = paidOrders
        .where((o) => o.paymentMethod.toLowerCase() == 'qris')
        .fold<int>(0, (sum, o) => sum + o.totalPrice);
    final cashRevenue = paidOrders
        .where((o) => o.paymentMethod.toLowerCase() == 'cash')
        .fold<int>(0, (sum, o) => sum + o.totalPrice);

    final filtered = paidOrders.where((o) {
      switch (_filter) {
        case 'Qris':
          return o.paymentMethod.toLowerCase() == 'qris';
        case 'Cash':
          return o.paymentMethod.toLowerCase() == 'cash';
        case 'Di Dapur':
          return !o.kitchenCompleted;
        case 'Selesai Dapur':
          return o.kitchenCompleted;
        default:
          return true;
      }
    }).toList();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WeCafeHeader(
                  badgeMode: WeCafeHeaderBadgeMode.cashier,
                  onBack: widget.onBack,
                  onLongPressLogo: widget.onLongPressLogo,
                ),
                if (widget.isOffline) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OfflineStatusBanner(onRetry: widget.onRetryOffline),
                ],
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Daily Total • Lihat Cepat',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Rekap pesanan selesai dibayar hari ini',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        AppColors.rosePrimary,
                        AppColors.rosePrimaryDark,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.rosePrimaryDark.withValues(alpha: 0.22),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL PEMASUKAN HARI INI',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: AppColors.white,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.2),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Text(
                              '${paidOrders.length} Lunas',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      CurrencyText(
                        totalRevenue,
                        symbol: 'Rp. ',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: _RevenueMetricTile(
                              label: 'QRIS',
                              amount: qrisRevenue,
                              icon: Icons.qr_code_2_rounded,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _RevenueMetricTile(
                              label: 'Cash',
                              amount: cashRevenue,
                              icon: Icons.payments_outlined,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: const <String>[
                      'Semua',
                      'Qris',
                      'Cash',
                      'Di Dapur',
                      'Selesai Dapur',
                    ].map((chip) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _DailyFilterChip(
                          label: chip,
                          selected: _filter == chip,
                          onTap: () => setState(() => _filter = chip),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: filtered.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.lg,
                          ),
                          child: EmptyErrorView.empty(
                            compact: true,
                            title: 'Belum Ada Transaksi Lunas',
                            message:
                                'Pesanan yang sudah ditandai DONE oleh kasir akan otomatis masuk di sini.',
                          ),
                        )
                      : Column(
                          children: filtered.map((order) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: InkWell(
                                onTap: () => widget.onSelectOrder(order.id),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.blushCard,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 54,
                                        height: 54,
                                        decoration: BoxDecoration(
                                          color: AppColors.white,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Text(
                                              'TBL',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    AppColors.rosePrimaryDark,
                                              ),
                                            ),
                                            Text(
                                              order.paddedTable,
                                              style: const TextStyle(
                                                fontSize: 19,
                                                height: 1.0,
                                                fontWeight: FontWeight.w900,
                                                color:
                                                    AppColors.rosePrimaryDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  order.paymentMethod
                                                      .toUpperCase(),
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors
                                                        .rosePrimaryDark,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  '• ${order.paidAtLabel ?? order.createdAtLabel}',
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: order.kitchenCompleted
                                                    ? AppColors.statusPaidBg
                                                    : AppColors
                                                        .statusPreparingBg,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadius.pill,
                                                ),
                                              ),
                                              child: Text(
                                                order.kitchenCompleted
                                                    ? 'Dapur: Selesai'
                                                    : 'Dapur: Diproses',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                  color: order.kitchenCompleted
                                                      ? AppColors.statusPaidText
                                                      : AppColors
                                                          .statusPreparingText,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          CurrencyText(
                                            order.totalPrice,
                                            symbol: 'Rp. ',
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.rosePrimaryDark,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          const Text(
                                            'Lihat Bill >',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.rosePrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          ),
        ),
        WeCafeBottomPillBar(
          child: ElevatedButton.icon(
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 17),
            label: const Text('Kembali ke Daftar Order'),
          ),
        ),
      ],
    );
  }
}

class _RevenueMetricTile extends StatelessWidget {
  const _RevenueMetricTile({
    required this.label,
    required this.amount,
    required this.icon,
  });

  final String label;
  final int amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                CurrencyText(
                  amount,
                  symbol: 'Rp. ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyFilterChip extends StatelessWidget {
  const _DailyFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.rosePrimaryDark : AppColors.blushSoft,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: selected ? AppColors.white : AppColors.rosePrimaryDark,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 4. Kitchen Dashboard (`Kitchen Mode.png`)
// ============================================================================
class KitchenDashboardPreview extends StatelessWidget {
  const KitchenDashboardPreview({
    super.key,
    required this.orders,
    required this.isOffline,
    required this.onToggleKitchenItem,
    required this.onConfirmKitchenOrderFinish,
    required this.onLogout,
    required this.onRetryOffline,
    this.isAdminView = false,
    this.onLongPressLogo,
  });

  final List<PreviewOrderModel> orders;
  final bool isOffline;
  final void Function(String orderId, String itemId) onToggleKitchenItem;
  final ValueChanged<String> onConfirmKitchenOrderFinish;
  final VoidCallback onLogout;
  final VoidCallback onRetryOffline;
  final bool isAdminView;
  final VoidCallback? onLongPressLogo;

  @override
  Widget build(BuildContext context) {
    final kitchenQueue =
        orders.where((o) => o.isPaid && !o.kitchenCompleted).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WeCafeHeader(
            badgeMode: WeCafeHeaderBadgeMode.kitchen,
            onLongPressLogo: onLongPressLogo,
            trailingActions: [
              IconButton(
                onPressed: onLogout,
                icon: Icon(
                  isAdminView ? Icons.arrow_back_rounded : Icons.logout_rounded,
                  color: AppColors.rosePrimaryDark,
                  size: 21,
                ),
                tooltip: isAdminView
                    ? 'Kembali ke Admin Mode'
                    : 'Keluar Kitchen Mode',
              ),
            ],
          ),
          if (isOffline) ...[
            const SizedBox(height: AppSpacing.sm),
            OfflineStatusBanner(onRetry: onRetryOffline),
          ],
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Check The Order Please!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${kitchenQueue.length} Antrean Lunas',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.rosePrimaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: kitchenQueue.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: EmptyErrorView.empty(
                      compact: true,
                      title: 'Semua Pesanan Selesai Dimasak',
                      message:
                          'Pesanan baru yang sudah dikonfirmasi bayar oleh Kasir akan otomatis muncul di sini.',
                      icon: Icons.soup_kitchen_rounded,
                    ),
                  )
                : Column(
                    children: kitchenQueue.map((order) {
                      final allItemsDone = order.allKitchenItemsDone;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.blushCard,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text(
                                      'TABLE ',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.rosePrimaryDark,
                                      ),
                                    ),
                                    Text(
                                      order.paddedTable,
                                      style: const TextStyle(
                                        fontSize: 28,
                                        height: 0.95,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.rosePrimaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.blushCardStrong,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      allItemsDone
                                          ? 'READY TO FINISH'
                                          : 'UNFINISHED',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.rosePrimaryDark,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    ...order.items.map((item) {
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 7),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '${item.quantity} ${item.menuName}',
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors
                                                          .rosePrimaryDark,
                                                    ),
                                                  ),
                                                  if (item.notes.isNotEmpty)
                                                    Text(
                                                      'Note: ${item.notes}',
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        fontStyle:
                                                            FontStyle.italic,
                                                        color: AppColors
                                                            .roseAccentText,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                            _KitchenPillButton(
                                              label: item.isKitchenDone
                                                  ? 'DONE'
                                                  : 'ON PROG',
                                              isDone: item.isKitchenDone,
                                              onTap: () => onToggleKitchenItem(
                                                order.id,
                                                item.id,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                    const SizedBox(height: AppSpacing.sm),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'CONFIRM FINISH:',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.rosePrimaryDark,
                                          ),
                                        ),
                                        _KitchenPillButton(
                                          label: allItemsDone
                                              ? 'DONE'
                                              : 'ON PROG',
                                          isDone: allItemsDone,
                                          onTap: () =>
                                              onConfirmKitchenOrderFinish(
                                            order.id,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _KitchenPillButton extends StatelessWidget {
  const _KitchenPillButton({
    required this.label,
    required this.isDone,
    required this.onTap,
  });

  final String label;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 96,
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        decoration: BoxDecoration(
          color: isDone ? AppColors.kitchenDone : AppColors.kitchenPill,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: AppColors.white,
          ),
        ),
      ),
    );
  }
}
