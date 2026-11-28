import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'widgets/widgets.dart';

/// Preview-only immutable menu model for Phase 1 UI gallery & state testing.
/// Prefixed with `Preview` to avoid colliding with Member 2/3 domain models.
@immutable
class PreviewMenuItem {
  const PreviewMenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.imageUrl = '',
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final String imageUrl;
}

/// Preview-only immutable cart item model including optional per-item [notes].
@immutable
class PreviewCartItem {
  const PreviewCartItem({
    required this.menu,
    required this.quantity,
    this.notes = '',
  });

  final PreviewMenuItem menu;
  final int quantity;
  final String notes;
}

/// Preview-only order line item.
@immutable
class PreviewOrderItem {
  const PreviewOrderItem({
    required this.menuName,
    required this.quantity,
    required this.price,
    this.notes = '',
  });

  final String menuName;
  final int quantity;
  final int price;
  final String notes;
}

/// Preview-only immutable order model supporting all 4 lifecycle statuses.
@immutable
class PreviewOrderModel {
  const PreviewOrderModel({
    required this.id,
    required this.tableNumber,
    required this.status,
    required this.totalPrice,
    required this.createdAtLabel,
    required this.items,
  });

  final String id;
  final int tableNumber;
  final String status;
  final int totalPrice;
  final String createdAtLabel;
  final List<PreviewOrderItem> items;
}

/// Static dummy datasets representing realistic OZEIS Cafe items & orders.
abstract final class PreviewDummyData {
  static const List<String> categories = <String>[
    'All',
    'Coffee',
    'Non-Coffee',
    'Food',
    'Snack',
  ];

  static const List<PreviewMenuItem> menus = <PreviewMenuItem>[
    PreviewMenuItem(
      id: 'menu-1',
      name: 'OZEIS Signature Latte',
      category: 'Coffee',
      price: 28000,
    ),
    PreviewMenuItem(
      id: 'menu-2',
      name: 'Americano Iced',
      category: 'Coffee',
      price: 22000,
    ),
    PreviewMenuItem(
      id: 'menu-3',
      name: 'Matcha Cream Latte',
      category: 'Non-Coffee',
      price: 30000,
    ),
    PreviewMenuItem(
      id: 'menu-4',
      name: 'Lychee Yakult Breeze',
      category: 'Non-Coffee',
      price: 26000,
    ),
    PreviewMenuItem(
      id: 'menu-5',
      name: 'Chicken Katsu Rice Bowl',
      category: 'Food',
      price: 38000,
    ),
    PreviewMenuItem(
      id: 'menu-6',
      name: 'Truffle Butter Fries',
      category: 'Snack',
      price: 24000,
    ),
  ];

  static const List<PreviewCartItem> cartItems = <PreviewCartItem>[
    PreviewCartItem(
      menu: PreviewMenuItem(
        id: 'menu-1',
        name: 'OZEIS Signature Latte',
        category: 'Coffee',
        price: 28000,
      ),
      quantity: 2,
      notes: 'Less ice, half sugar',
    ),
    PreviewCartItem(
      menu: PreviewMenuItem(
        id: 'menu-5',
        name: 'Chicken Katsu Rice Bowl',
        category: 'Food',
        price: 38000,
      ),
      quantity: 1,
      notes: 'Extra sauce',
    ),
    PreviewCartItem(
      menu: PreviewMenuItem(
        id: 'menu-6',
        name: 'Truffle Butter Fries',
        category: 'Snack',
        price: 24000,
      ),
      quantity: 1,
    ),
  ];

  static int get cartTotalPrice => cartItems.fold<int>(
        0,
        (sum, item) => sum + (item.menu.price * item.quantity),
      );

  static const List<PreviewOrderModel> orders = <PreviewOrderModel>[
    PreviewOrderModel(
      id: 'ord-94a1f2c0',
      tableNumber: 5,
      status: 'pending',
      totalPrice: 94000,
      createdAtLabel: 'Baru saja',
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          menuName: 'OZEIS Signature Latte',
          quantity: 2,
          price: 28000,
          notes: 'Less ice',
        ),
        PreviewOrderItem(
          menuName: 'Chicken Katsu Rice Bowl',
          quantity: 1,
          price: 38000,
        ),
      ],
    ),
    PreviewOrderModel(
      id: 'ord-83b2e1d4',
      tableNumber: 5,
      status: 'preparing',
      totalPrice: 52000,
      createdAtLabel: '8 menit lalu',
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          menuName: 'Matcha Cream Latte',
          quantity: 1,
          price: 30000,
          notes: 'Normal ice',
        ),
        PreviewOrderItem(
          menuName: 'Americano Iced',
          quantity: 1,
          price: 22000,
        ),
      ],
    ),
    PreviewOrderModel(
      id: 'ord-72c3d0a8',
      tableNumber: 5,
      status: 'served',
      totalPrice: 50000,
      createdAtLabel: '22 menit lalu',
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          menuName: 'Lychee Yakult Breeze',
          quantity: 1,
          price: 26000,
        ),
        PreviewOrderItem(
          menuName: 'Truffle Butter Fries',
          quantity: 1,
          price: 24000,
        ),
      ],
    ),
    PreviewOrderModel(
      id: 'ord-61d4c9b2',
      tableNumber: 3,
      status: 'paid',
      totalPrice: 66000,
      createdAtLabel: 'Kemarin, 19:40',
      items: <PreviewOrderItem>[
        PreviewOrderItem(
          menuName: 'OZEIS Signature Latte',
          quantity: 1,
          price: 28000,
        ),
        PreviewOrderItem(
          menuName: 'Chicken Katsu Rice Bowl',
          quantity: 1,
          price: 38000,
        ),
      ],
    ),
  ];
}

/// Interactive preview state selector matching `MEMBER1_PLAN.md` Section 4.
enum PreviewViewState {
  normal('Normal'),
  loading('Loading'),
  empty('Kosong'),
  offline('Offline Banner'),
  error('Error');

  const PreviewViewState(this.label);
  final String label;
}

/// Interactive target selector covering the Design System and all 7 Phase 2 views.
enum PreviewScreenTarget {
  designSystem('Design System'),
  landing('LandingView'),
  auth('AuthView'),
  qrScanner('QrScannerView'),
  menuCatalog('MenuCatalogView'),
  cartSheet('CartSheetView'),
  orderStatus('OrderStatusView'),
  orderHistory('OrderHistoryView');

  const PreviewScreenTarget(this.label);
  final String label;
}

/// Standalone interactive gallery to inspect the WeCafe design system tokens,
/// reusable widgets, and Phase 2 screen slots across all 5 states without
/// needing API calls, auth, or routing.
class UiPreviewGallery extends StatefulWidget {
  const UiPreviewGallery({super.key});

  @override
  State<UiPreviewGallery> createState() => _UiPreviewGalleryState();
}

class _UiPreviewGalleryState extends State<UiPreviewGallery> {
  PreviewScreenTarget _selectedTarget = PreviewScreenTarget.designSystem;
  PreviewViewState _selectedState = PreviewViewState.normal;
  int _selectedOrderStatusIndex = 0;

  void _triggerCallbackSnackBar(String name) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Callback triggered: $name'),
          duration: const Duration(milliseconds: 1400),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('OZEIS'),
            SizedBox(width: 2),
            Text(
              'Cafe',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            SizedBox(width: AppSpacing.sm),
            _GalleryTag(label: 'UI Preview'),
          ],
        ),
      ),
      body: Column(
        children: [
          _GalleryControlBar(
            selectedTarget: _selectedTarget,
            selectedState: _selectedState,
            onSelectTarget: (target) {
              setState(() => _selectedTarget = target);
            },
            onSelectState: (state) {
              setState(() => _selectedState = state);
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: _selectedTarget == PreviewScreenTarget.designSystem
                  ? _DesignSystemCatalog(
                      viewState: _selectedState,
                      onTriggerCallback: _triggerCallbackSnackBar,
                    )
                  : _Phase2ViewSlot(
                      target: _selectedTarget,
                      viewState: _selectedState,
                      selectedOrderStatusIndex: _selectedOrderStatusIndex,
                      onSelectOrderStatusIndex: (index) {
                        setState(() => _selectedOrderStatusIndex = index);
                      },
                      onTriggerCallback: _triggerCallbackSnackBar,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GalleryTag extends StatelessWidget {
  const _GalleryTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.accentBg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.accentSoft),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.accentDark,
        ),
      ),
    );
  }
}

class _GalleryControlBar extends StatelessWidget {
  const _GalleryControlBar({
    required this.selectedTarget,
    required this.selectedState,
    required this.onSelectTarget,
    required this.onSelectState,
  });

  final PreviewScreenTarget selectedTarget;
  final PreviewViewState selectedState;
  final ValueChanged<PreviewScreenTarget> onSelectTarget;
  final ValueChanged<PreviewViewState> onSelectState;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: PreviewScreenTarget.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final target = PreviewScreenTarget.values[index];
                final isSelected = target == selectedTarget;
                return ChoiceChip(
                  label: Text(target.label),
                  selected: isSelected,
                  onSelected: (_) => onSelectTarget(target),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              itemCount: PreviewViewState.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final state = PreviewViewState.values[index];
                final isSelected = state == selectedState;
                return FilterChip(
                  label: Text(state.label),
                  selected: isSelected,
                  selectedColor: AppColors.accent,
                  backgroundColor: AppColors.slate50,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.white : AppColors.slate600,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                  onSelected: (_) => onSelectState(state),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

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
            onRetry: () => onTriggerCallback('onRetryConnection'),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        const _SectionHeader(
          title: '1. Minimalist Slate Palette',
          subtitle: 'Slate 50 background, Slate 200 border, Slate 900 primary, Blue 600 accent',
        ),
        const SizedBox(height: AppSpacing.md),
        const Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _ColorSwatchCard(label: 'Slate 50', hex: '#F8FAFC', color: AppColors.slate50),
            _ColorSwatchCard(label: 'Slate 200', hex: '#E2E8F0', color: AppColors.slate200),
            _ColorSwatchCard(label: 'Slate 500', hex: '#64748B', color: AppColors.slate500, lightText: true),
            _ColorSwatchCard(label: 'Slate 900', hex: '#0F172A', color: AppColors.slate900, lightText: true),
            _ColorSwatchCard(label: 'Blue 600', hex: '#2563EB', color: AppColors.accent, lightText: true),
            _ColorSwatchCard(label: 'Red 600', hex: '#DC2626', color: AppColors.error, lightText: true),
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
          title: '3. CurrencyText & Typography',
          subtitle: 'Tabular Indonesian Rupiah formatting and Slate text hierarchy',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('OZEIS Signature Latte', style: textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Ruko Flavour Walk, Citra Garden, Blk. D15 No.D12',
                  style: textTheme.bodyMedium,
                ),
                const Divider(height: AppSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Single Item', style: textTheme.bodyMedium),
                    CurrencyText(28000, style: textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Cart Total', style: textTheme.bodyMedium),
                    CurrencyText(
                      PreviewDummyData.cartTotalPrice,
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Large Format', style: textTheme.bodyMedium),
                    CurrencyText(1250000, style: textTheme.titleSmall),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const _SectionHeader(
          title: '4. Buttons & Form Inputs',
          subtitle: 'Primary Slate 900, Accent Blue 600, Outlined Slate 300, and InputDecorationTheme',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton(
                  onPressed: () => onTriggerCallback('Primary ElevatedButton'),
                  child: const Text('Start Ordering (Slate 900)'),
                ),
                const SizedBox(height: AppSpacing.sm),
                FilledButton(
                  onPressed: () => onTriggerCallback('Accent FilledButton'),
                  child: const Text('Proses Pesanan (Blue 600)'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => onTriggerCallback('Secondary OutlinedButton'),
                  child: const Text('Find Us (Outlined)'),
                ),
                const SizedBox(height: AppSpacing.md),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Catatan Pesanan',
                    hintText: 'Contoh: Less ice, half sugar',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        _SectionHeader(
          title: '5. Live State Preview (${viewState.label})',
          subtitle: 'Responds directly to the state chips above',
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
          onAction: () => onTriggerCallback('onBrowseMenu'),
        );
      case PreviewViewState.error:
        return EmptyErrorView.error(
          title: 'Gagal Memuat Data',
          message: 'Terjadi gangguan jaringan saat mengambil daftar menu.',
          onAction: () => onTriggerCallback('onRefresh'),
        );
      case PreviewViewState.offline:
      case PreviewViewState.normal:
        return Column(
          children: [
            const OrderCardSkeleton(),
            const SizedBox(height: AppSpacing.md),
            EmptyErrorView.offline(
              compact: true,
              onAction: () => onTriggerCallback('onRetryOffline'),
            ),
          ],
        );
    }
  }
}

class _Phase2ViewSlot extends StatelessWidget {
  const _Phase2ViewSlot({
    required this.target,
    required this.viewState,
    required this.selectedOrderStatusIndex,
    required this.onSelectOrderStatusIndex,
    required this.onTriggerCallback,
  });

  final PreviewScreenTarget target;
  final PreviewViewState viewState;
  final int selectedOrderStatusIndex;
  final ValueChanged<int> onSelectOrderStatusIndex;
  final ValueChanged<String> onTriggerCallback;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (viewState == PreviewViewState.offline) ...[
          OfflineStatusBanner(
            onRetry: () => onTriggerCallback('onRefresh'),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        _buildBodyByState(context),
      ],
    );
  }

  Widget _buildBodyByState(BuildContext context) {
    if (viewState == PreviewViewState.loading) {
      switch (target) {
        case PreviewScreenTarget.menuCatalog:
          return const MenuGridSkeleton(itemCount: 4);
        case PreviewScreenTarget.orderHistory:
        case PreviewScreenTarget.orderStatus:
          return const OrderListSkeleton(itemCount: 3);
        case PreviewScreenTarget.designSystem:
        case PreviewScreenTarget.landing:
        case PreviewScreenTarget.auth:
        case PreviewScreenTarget.qrScanner:
        case PreviewScreenTarget.cartSheet:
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

    if (viewState == PreviewViewState.empty) {
      return EmptyErrorView.empty(
        title: 'Data ${target.label} Kosong',
        message: 'Belum ada data untuk ditampilkan pada state kosong.',
        actionLabel: 'Muat Ulang',
        onAction: () => onTriggerCallback('${target.label}.onRefresh'),
      );
    }

    if (viewState == PreviewViewState.error) {
      return EmptyErrorView.error(
        title: 'Error pada ${target.label}',
        message: 'Simulasi errorMessage dari controller / repository.',
        onAction: () => onTriggerCallback('${target.label}.onRetry'),
      );
    }

    // Normal & Offline states show Phase 1 scaffold slot backed by PreviewDummyData.
    // TODO(Phase 2): Replace each slot with the real `*View` widget from
    // `lib/features/*/presentation/views/` once implemented in Phase 2.
    switch (target) {
      case PreviewScreenTarget.menuCatalog:
        return _DummyMenuCatalogPreview(
          onSelectMenu: (menu) =>
              onTriggerCallback('onAddToCart(${menu.name})'),
        );
      case PreviewScreenTarget.cartSheet:
        return _DummyCartPreview(
          onCheckout: () => onTriggerCallback('onCheckout'),
        );
      case PreviewScreenTarget.orderStatus:
        return _DummyOrderStatusPreview(
          selectedIndex: selectedOrderStatusIndex,
          onSelectIndex: onSelectOrderStatusIndex,
          onOrderMore: () => onTriggerCallback('onOrderMore'),
        );
      case PreviewScreenTarget.orderHistory:
        return _DummyOrderHistoryPreview(
          onSelectOrder: (id) => onTriggerCallback('onSelectOrder($id)'),
        );
      case PreviewScreenTarget.landing:
      case PreviewScreenTarget.auth:
      case PreviewScreenTarget.qrScanner:
      case PreviewScreenTarget.designSystem:
        return _Phase2PendingSlotCard(
          viewName: target.label,
          onAction: () => onTriggerCallback('${target.label}.primaryAction'),
        );
    }
  }
}

class _DummyMenuCatalogPreview extends StatelessWidget {
  const _DummyMenuCatalogPreview({required this.onSelectMenu});

  final ValueChanged<PreviewMenuItem> onSelectMenu;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          title: 'MenuCatalogView Slot (Phase 2)',
          subtitle: 'Meja #5 • Data dummy 4 kategori tanpa teks deskripsi',
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: PreviewDummyData.menus.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            mainAxisExtent: 174,
          ),
          itemBuilder: (context, index) {
            final menu = PreviewDummyData.menus[index];
            return InkWell(
              onTap: () => onSelectMenu(menu),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 82,
                      width: double.infinity,
                      color: AppColors.slate100,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.local_cafe_outlined,
                        color: AppColors.slate400,
                        size: 28,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            menu.category.toUpperCase(),
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            menu.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          CurrencyText(menu.price, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _DummyCartPreview extends StatelessWidget {
  const _DummyCartPreview({required this.onCheckout});

  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('CartSheetView Slot (Phase 2)', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Menampilkan PreviewCartItem lengkap dengan catatan opsional (notes)',
              style: textTheme.bodySmall,
            ),
            const Divider(height: AppSpacing.xl),
            ...PreviewDummyData.cartItems.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.menu.name, style: textTheme.titleSmall),
                            const SizedBox(height: 2),
                            CurrencyText(
                              item.menu.price * item.quantity,
                              style: textTheme.bodySmall,
                            ),
                            if (item.notes.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Catatan: ${item.notes}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.accentDark,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Text('${item.quantity}x', style: textTheme.labelLarge),
                    ],
                  ),
                ),
              );
            }),
            const Divider(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Pembayaran', style: textTheme.bodyMedium),
                CurrencyText(
                  PreviewDummyData.cartTotalPrice,
                  style: textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: onCheckout,
              child: const Text('Proses Pesanan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DummyOrderStatusPreview extends StatelessWidget {
  const _DummyOrderStatusPreview({
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.onOrderMore,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onOrderMore;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final order = PreviewDummyData.orders[selectedIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: List.generate(PreviewDummyData.orders.length, (index) {
            final item = PreviewDummyData.orders[index];
            return ChoiceChip(
              label: Text(item.status.toUpperCase()),
              selected: index == selectedIndex,
              onSelected: (_) => onSelectIndex(index),
            );
          }),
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Meja #${order.tableNumber}',
                          style: textTheme.titleLarge,
                        ),
                        Text('ID: ${order.id}', style: textTheme.bodySmall),
                      ],
                    ),
                    StatusBadge(status: order.status),
                  ],
                ),
                const Divider(height: AppSpacing.xl),
                ...order.items.map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${line.quantity}x ${line.menuName}',
                            style: textTheme.bodyLarge,
                          ),
                        ),
                        CurrencyText(
                          line.price * line.quantity,
                          style: textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: AppSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: textTheme.bodyMedium),
                    CurrencyText(order.totalPrice, style: textTheme.titleLarge),
                  ],
                ),
                if (order.status == 'paid') ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.statusPaidBg,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.statusPaidBorder),
                    ),
                    child: const Text(
                      'Pesanan kamu sudah siap! Silakan ambil di konter.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.statusPaidText,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton(
                  onPressed: onOrderMore,
                  child: const Text('Order Makanan Lain'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DummyOrderHistoryPreview extends StatelessWidget {
  const _DummyOrderHistoryPreview({required this.onSelectOrder});

  final ValueChanged<String> onSelectOrder;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: PreviewDummyData.orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final order = PreviewDummyData.orders[index];
        return InkWell(
          onTap: () => onSelectOrder(order.id),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Meja #${order.tableNumber}',
                        style: textTheme.titleMedium,
                      ),
                      StatusBadge(status: order.status, compact: true),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${order.id} • ${order.createdAtLabel}',
                    style: textTheme.bodySmall,
                  ),
                  const Divider(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${order.items.length} menu',
                        style: textTheme.bodyMedium,
                      ),
                      CurrencyText(
                        order.totalPrice,
                        style: textTheme.titleSmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Phase2PendingSlotCard extends StatelessWidget {
  const _Phase2PendingSlotCard({
    required this.viewName,
    required this.onAction,
  });

  final String viewName;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _GalleryTag(label: 'Phase 2 Slot'),
            const SizedBox(height: AppSpacing.md),
            Text(viewName, style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Kerangka preview siap disambungkan ke $viewName pada Fase 2 sesuai kontrak parameter di MEMBER1_PLAN.md.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: onAction,
              child: Text('Test $viewName Callback'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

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
    final fg = lightText ? AppColors.white : AppColors.slate900;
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
              color: fg.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
