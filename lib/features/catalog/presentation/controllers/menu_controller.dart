import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wecafe/core/models/cart_item.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/features/catalog/data/menu_repository.dart';

/// Derives distinct non-empty menu categories preserving catalog ordering.
List<String> extractMenuCategories(List<MenuItem> menus) {
  final seen = <String>{};
  final categories = <String>[];
  for (final menu in menus) {
    final trimmed = menu.category.trim();
    if (trimmed.isNotEmpty && seen.add(trimmed)) {
      categories.add(trimmed);
    }
  }
  return categories;
}

/// Immutable state for the menu catalog screen.
@immutable
class MenuState {
  const MenuState({
    this.menus = const <MenuItem>[],
    this.categories = const <String>[],
    this.selectedCategory = '',
    this.searchQuery = '',
    this.isLoading = false,
    this.hasLoaded = false,
    this.isOfflineCache = false,
    this.errorMessage,
  });

  final List<MenuItem> menus;
  final List<String> categories;
  final String selectedCategory;
  final String searchQuery;
  final bool isLoading;
  final bool hasLoaded;
  final bool isOfflineCache;
  final String? errorMessage;

  MenuState copyWith({
    List<MenuItem>? menus,
    List<String>? categories,
    String? selectedCategory,
    String? searchQuery,
    bool? isLoading,
    bool? hasLoaded,
    bool? isOfflineCache,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MenuState(
      menus: menus ?? this.menus,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      isOfflineCache: isOfflineCache ?? this.isOfflineCache,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Riverpod controller loading catalog menus, category filters, and search query.
class MenuController extends Notifier<MenuState> {
  @override
  MenuState build() => const MenuState();

  /// Loads menus on initial catalog entry if not yet loaded.
  Future<void> loadMenusIfNeeded() async {
    if (state.hasLoaded || state.isLoading) {
      return;
    }
    await loadMenus();
  }

  /// Fetches menus from [MenuRepository] with automatic offline cache fallback.
  Future<void> loadMenus() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await ref
          .read(menuRepositoryProvider)
          .fetchAvailableMenus();
      final categories = extractMenuCategories(result.menus);
      final nextSelected = categories.contains(state.selectedCategory)
          ? state.selectedCategory
          : (categories.isNotEmpty ? categories.first : '');

      state = state.copyWith(
        menus: result.menus,
        categories: categories,
        selectedCategory: nextSelected,
        isLoading: false,
        hasLoaded: true,
        isOfflineCache: result.isFromCache,
        clearError: true,
      );
    } on MenuRepositoryException catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        errorMessage: e.message,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        errorMessage: 'Gagal memuat daftar menu.',
      );
    }
  }

  /// Selects an active menu category tab.
  void selectCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  /// Updates the live search filter query.
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

/// Provides [MenuController] across the catalog feature.
final menuControllerProvider = NotifierProvider<MenuController, MenuState>(
  MenuController.new,
);

/// Temporary catalog cart state supporting `+`/`-` adjustments on [MenuCatalogScreen]
/// until Member 3 integrates `features/checkout/`.
@immutable
class CatalogCartState {
  const CatalogCartState({this.items = const <CartItem>[]});

  final List<CartItem> items;

  int get totalCount => items.fold<int>(0, (sum, item) => sum + item.quantity);

  int get totalPrice => items.fold<int>(0, (sum, item) => sum + item.subtotal);

  bool get isEmpty => items.isEmpty;
}

/// Riverpod controller managing catalog item quantities.
class CatalogCartController extends Notifier<CatalogCartState> {
  @override
  CatalogCartState build() => const CatalogCartState();

  /// Adds, increments, decrements, or removes [menu] by [delta].
  void updateQuantity(MenuItem menu, int delta) {
    final currentItems = state.items;
    final index = currentItems.indexWhere((item) => item.menu.id == menu.id);

    if (index == -1) {
      if (delta <= 0) {
        return;
      }
      state = CatalogCartState(
        items: <CartItem>[...currentItems, CartItem(menu: menu, quantity: delta)],
      );
      return;
    }

    final existing = currentItems[index];
    final nextQuantity = existing.quantity + delta;
    final updated = List<CartItem>.from(currentItems);
    if (nextQuantity <= 0) {
      updated.removeAt(index);
    } else {
      updated[index] = existing.copyWith(quantity: nextQuantity);
    }
    state = CatalogCartState(items: updated);
  }

  /// Empties all items from the catalog cart.
  void clear() {
    state = const CatalogCartState();
  }
}

/// Provides [CatalogCartController] across the catalog feature.
final catalogCartProvider =
    NotifierProvider<CatalogCartController, CatalogCartState>(
      CatalogCartController.new,
    );
