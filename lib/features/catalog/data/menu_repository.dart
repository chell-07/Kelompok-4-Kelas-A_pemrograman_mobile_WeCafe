import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wecafe/core/config/env.dart';
import 'package:wecafe/core/database/local_db.dart';
import 'package:wecafe/core/database/supabase_provider.dart';
import 'package:wecafe/core/models/menu_item.dart';
import 'package:wecafe/core/models/preview_mappers.dart';
import 'package:wecafe/design_system/preview/preview_models.dart';

/// Result returned by [MenuRepository.fetchAvailableMenus].
@immutable
class MenuFetchResult {
  const MenuFetchResult({
    required this.menus,
    required this.isFromCache,
  });

  final List<MenuItem> menus;
  final bool isFromCache;
}

/// Domain exception thrown when neither remote nor cached menus can be loaded.
class MenuRepositoryException implements Exception {
  const MenuRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Local cache abstraction for storing and reading offline menu items.
abstract interface class MenuCacheDataSource {
  Future<List<MenuItem>> readAvailableMenus();

  Future<void> replaceMenus(List<MenuItem> menus);
}

/// Drift-backed [MenuCacheDataSource] operating on `cached_menus`.
class DriftMenuCacheDataSource implements MenuCacheDataSource {
  DriftMenuCacheDataSource(this._localDb);

  final AppDatabase _localDb;

  @override
  Future<List<MenuItem>> readAvailableMenus() async {
    final rows = await _localDb.getAvailableCachedMenus();
    return rows
        .map(
          (row) => MenuItem(
            id: row.id,
            name: row.name,
            category: row.category,
            price: row.price,
            imageUrl: row.imageUrl,
            isAvailable: row.isAvailable,
            createdAt: row.createdAt,
          ),
        )
        .toList();
  }

  @override
  Future<void> replaceMenus(List<MenuItem> menus) async {
    final entries = menus
        .map(
          (menu) => CachedMenusCompanion.insert(
            id: menu.id,
            name: menu.name,
            category: menu.category,
            price: menu.price,
            imageUrl: Value(menu.imageUrl),
            isAvailable: Value(menu.isAvailable),
            createdAt: Value(menu.createdAt),
          ),
        )
        .toList();
    await _localDb.replaceCachedMenus(entries);
  }
}

/// Loader function returning remote available menu items.
typedef RemoteMenusLoader = Future<List<MenuItem>> Function();

/// Contract for fetching catalog menus with offline cache support.
abstract interface class MenuRepository {
  Future<MenuFetchResult> fetchAvailableMenus();

  Future<List<MenuItem>> getCachedMenus();
}

/// Offline-first [MenuRepository] fetching remote menus and falling back to
/// local cache when the remote request fails.
class OfflineFirstMenuRepository implements MenuRepository {
  OfflineFirstMenuRepository({
    required this._loadRemoteMenus,
    required this._cache,
  });

  final RemoteMenusLoader _loadRemoteMenus;
  final MenuCacheDataSource _cache;

  @override
  Future<MenuFetchResult> fetchAvailableMenus() async {
    try {
      final remoteMenus = await _loadRemoteMenus();
      try {
        await _cache.replaceMenus(remoteMenus);
      } catch (_) {
        // Best-effort cache write; keep remote results available.
      }
      return MenuFetchResult(menus: remoteMenus, isFromCache: false);
    } catch (_) {
      final cached = await _cache.readAvailableMenus();
      if (cached.isNotEmpty) {
        return MenuFetchResult(menus: cached, isFromCache: true);
      }
      throw const MenuRepositoryException(
        'Gagal memuat daftar menu. Periksa koneksi internet Anda.',
      );
    }
  }

  @override
  Future<List<MenuItem>> getCachedMenus() {
    return _cache.readAvailableMenus();
  }
}

/// Provides the Drift-backed [MenuCacheDataSource].
final menuCacheDataSourceProvider = Provider<MenuCacheDataSource>((ref) {
  return DriftMenuCacheDataSource(ref.watch(localDbProvider));
});

/// Provides the active [MenuRepository] implementation.
final menuRepositoryProvider = Provider<MenuRepository>((ref) {
  final cache = ref.watch(menuCacheDataSourceProvider);

  if (!Env.isConfigured) {
    return OfflineFirstMenuRepository(
      loadRemoteMenus: () async => PreviewDummyData.menus
          .map((menu) => menu.toDomainMenuItem())
          .toList(),
      cache: cache,
    );
  }

  final client = ref.watch(supabaseClientProvider);
  return OfflineFirstMenuRepository(
    loadRemoteMenus: () async {
      final rows = await client
          .from('menus')
          .select(
            'id, name, category, price, image_url, is_available, created_at',
          )
          .eq('is_available', true)
          .order('category', ascending: true)
          .order('name', ascending: true);

      return rows
          .map((row) => MenuItem.fromJson(Map<String, dynamic>.from(row)))
          .toList();
    },
    cache: cache,
  );
});
