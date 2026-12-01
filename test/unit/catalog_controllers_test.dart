import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/core/models/cafe_table.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/features/catalog/data/menu_repository.dart';
import 'package:wecafe/features/catalog/presentation/controllers/menu_controller.dart';
import 'package:wecafe/features/catalog/presentation/controllers/table_controller.dart';

class _InMemoryMenuCache implements MenuCacheDataSource {
  _InMemoryMenuCache([List<MenuItem>? initial])
    : _items = List<MenuItem>.from(initial ?? const []);

  List<MenuItem> _items;
  int writeCount = 0;

  @override
  Future<List<MenuItem>> readAvailableMenus() async =>
      _items.where((item) => item.isAvailable).toList();

  @override
  Future<void> replaceMenus(List<MenuItem> menus) async {
    writeCount++;
    _items = List<MenuItem>.from(menus);
  }
}

class _ThrowingTableRepository implements TableRepository {
  @override
  Future<CafeTable?> findTableByNumber(int tableNumber) async {
    throw Exception('network error');
  }
}

class _StubMenuRepository implements MenuRepository {
  _StubMenuRepository({
    this.fetchResult,
    this.error,
  });

  final MenuFetchResult? fetchResult;
  final Object? error;

  @override
  Future<MenuFetchResult> fetchAvailableMenus() async {
    if (error != null) {
      throw error!;
    }
    return fetchResult!;
  }

  @override
  Future<List<MenuItem>> getCachedMenus() async {
    return fetchResult?.menus ?? const [];
  }
}

const _sampleMenus = <MenuItem>[
  MenuItem(
    id: 'm1',
    name: 'Carbonara',
    category: 'Main Course',
    price: 45000,
  ),
  MenuItem(
    id: 'm2',
    name: 'Authentic Matcha',
    category: 'Drink',
    price: 40000,
  ),
  MenuItem(
    id: 'm3',
    name: 'French Fries',
    category: 'Snack',
    price: 30000,
  ),
];

void main() {
  group('parseTableNumberFromQr', () {
    test('parses plain positive numbers', () {
      expect(parseTableNumberFromQr('23'), 23);
      expect(parseTableNumberFromQr('  7  '), 7);
    });

    test('parses HTTPS URLs, custom deep links, and relative paths', () {
      expect(
        parseTableNumberFromQr('https://wecafe.app/order?table=15'),
        15,
      );
      expect(parseTableNumberFromQr('wecafe://order?table=8'), 8);
      expect(parseTableNumberFromQr('ozeis://order?table=12'), 12);
      expect(parseTableNumberFromQr('/order?table=4'), 4);
      expect(parseTableNumberFromQr('table=19'), 19);
      expect(parseTableNumberFromQr('TABLE=5'), 5);
    });

    test('returns null for empty, non-positive, or malformed inputs', () {
      expect(parseTableNumberFromQr(''), isNull);
      expect(parseTableNumberFromQr('   '), isNull);
      expect(parseTableNumberFromQr('0'), isNull);
      expect(parseTableNumberFromQr('-4'), isNull);
      expect(parseTableNumberFromQr('abc'), isNull);
      expect(parseTableNumberFromQr('wecafe://order'), isNull);
      expect(parseTableNumberFromQr('https://wecafe.app/order?table=abc'), isNull);
      expect(parseTableNumberFromQr('https://wecafe.app/order?table=0'), isNull);
    });
  });

  group('TableController', () {
    test('selectTableByNumber sets activeTable when registered', () async {
      final container = ProviderContainer(
        overrides: [
          tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(tableControllerProvider.notifier)
          .selectTableByNumber(12);

      expect(ok, isTrue);
      final state = container.read(tableControllerProvider);
      expect(state.hasTable, isTrue);
      expect(state.tableNumber, 12);
      expect(state.errorMessage, isNull);
      expect(state.isValidating, isFalse);
    });

    test('selectTableByNumber sets error when table is not found', () async {
      final container = ProviderContainer(
        overrides: [
          tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(tableControllerProvider.notifier)
          .selectTableByNumber(99);

      expect(ok, isFalse);
      final state = container.read(tableControllerProvider);
      expect(state.hasTable, isFalse);
      expect(state.errorMessage, 'Meja #99 tidak ditemukan.');
    });

    test('selectTableFromQr parses URL and handles invalid QR', () async {
      final container = ProviderContainer(
        overrides: [
          tableRepositoryProvider.overrideWithValue(FakeTableRepository()),
        ],
      );
      addTearDown(container.dispose);

      final badOk = await container
          .read(tableControllerProvider.notifier)
          .selectTableFromQr('invalid-qr');
      expect(badOk, isFalse);
      expect(
        container.read(tableControllerProvider).errorMessage,
        'QR code tidak dikenali sebagai nomor meja valid.',
      );

      final goodOk = await container
          .read(tableControllerProvider.notifier)
          .selectTableFromQr('wecafe://order?table=5');
      expect(goodOk, isTrue);
      expect(container.read(tableControllerProvider).tableNumber, 5);
    });

    test('handles repository exception and clearTable resets state', () async {
      final container = ProviderContainer(
        overrides: [
          tableRepositoryProvider.overrideWithValue(_ThrowingTableRepository()),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(tableControllerProvider.notifier)
          .selectTableByNumber(5);
      expect(ok, isFalse);
      expect(
        container.read(tableControllerProvider).errorMessage,
        contains('Gagal memvalidasi meja #5'),
      );

      container.read(tableControllerProvider.notifier).clearTable();
      final cleared = container.read(tableControllerProvider);
      expect(cleared.hasTable, isFalse);
      expect(cleared.errorMessage, isNull);
    });
  });

  group('OfflineFirstMenuRepository', () {
    test('writes remote menus to cache and returns isFromCache=false', () async {
      final cache = _InMemoryMenuCache();
      final repo = OfflineFirstMenuRepository(
        loadRemoteMenus: () async => _sampleMenus,
        cache: cache,
      );

      final result = await repo.fetchAvailableMenus();

      expect(result.isFromCache, isFalse);
      expect(result.menus, _sampleMenus);
      expect(cache.writeCount, 1);
      expect(await cache.readAvailableMenus(), _sampleMenus);
    });

    test('falls back to cached menus when remote fails', () async {
      final cache = _InMemoryMenuCache(_sampleMenus);
      final repo = OfflineFirstMenuRepository(
        loadRemoteMenus: () async => throw Exception('offline'),
        cache: cache,
      );

      final result = await repo.fetchAvailableMenus();

      expect(result.isFromCache, isTrue);
      expect(result.menus, _sampleMenus);
    });

    test('throws MenuRepositoryException when remote fails and cache is empty', () async {
      final cache = _InMemoryMenuCache();
      final repo = OfflineFirstMenuRepository(
        loadRemoteMenus: () async => throw Exception('offline'),
        cache: cache,
      );

      expect(
        repo.fetchAvailableMenus,
        throwsA(isA<MenuRepositoryException>()),
      );
    });
  });

  group('MenuController & CatalogCartController', () {
    test('MenuController loads menus, extracts categories, and tracks offline flag', () async {
      final container = ProviderContainer(
        overrides: [
          menuRepositoryProvider.overrideWithValue(
            _StubMenuRepository(
              fetchResult: const MenuFetchResult(
                menus: _sampleMenus,
                isFromCache: true,
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(menuControllerProvider.notifier).loadMenus();

      final state = container.read(menuControllerProvider);
      expect(state.hasLoaded, isTrue);
      expect(state.isLoading, isFalse);
      expect(state.isOfflineCache, isTrue);
      expect(state.categories, ['Main Course', 'Drink', 'Snack']);
      expect(state.selectedCategory, 'Main Course');
      expect(state.errorMessage, isNull);

      container.read(menuControllerProvider.notifier).selectCategory('Drink');
      container.read(menuControllerProvider.notifier).setSearchQuery('Matcha');
      final updated = container.read(menuControllerProvider);
      expect(updated.selectedCategory, 'Drink');
      expect(updated.searchQuery, 'Matcha');
    });

    test('MenuController sets errorMessage when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          menuRepositoryProvider.overrideWithValue(
            _StubMenuRepository(
              error: const MenuRepositoryException('Tidak ada cache'),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(menuControllerProvider.notifier).loadMenus();

      final state = container.read(menuControllerProvider);
      expect(state.hasLoaded, isTrue);
      expect(state.menus, isEmpty);
      expect(state.errorMessage, 'Tidak ada cache');
    });

    test('CatalogCartController adds, updates, removes, and clears items', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final cart = container.read(catalogCartProvider.notifier);
      cart.updateQuantity(_sampleMenus[0], 1);
      cart.updateQuantity(_sampleMenus[1], 2);

      var state = container.read(catalogCartProvider);
      expect(state.totalCount, 3);
      expect(state.totalPrice, 45000 + 80000);

      cart.updateQuantity(_sampleMenus[0], -1);
      state = container.read(catalogCartProvider);
      expect(state.items.length, 1);
      expect(state.totalCount, 2);
      expect(state.totalPrice, 80000);

      cart.clear();
      expect(container.read(catalogCartProvider).isEmpty, isTrue);
    });
  });
}
