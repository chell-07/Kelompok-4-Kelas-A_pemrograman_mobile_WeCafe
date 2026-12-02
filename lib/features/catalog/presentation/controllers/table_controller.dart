import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wecafe/core/config/env.dart';
import 'package:wecafe/core/database/supabase_provider.dart';
import 'package:wecafe/core/models/cafe_table.dart';

/// Parses a positive table number from raw QR code payloads.
///
/// Supported formats:
/// - Plain integer (e.g. `'23'`)
/// - HTTP/HTTPS URL with `?table=N` (e.g. `'https://wecafe.app/order?table=23'`)
/// - Deep links (`'wecafe://order?table=23'`, `'ozeis://order?table=23'`)
/// - Relative path (`'/order?table=23'`)
/// - Key-value string (`'table=23'`)
int? parseTableNumberFromQr(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final direct = int.tryParse(trimmed);
  if (direct != null) {
    return direct > 0 ? direct : null;
  }

  if (trimmed.toLowerCase().startsWith('table=')) {
    final value = trimmed.substring('table='.length).trim();
    final parsed = int.tryParse(value);
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  final uri = Uri.tryParse(trimmed);
  if (uri != null && uri.queryParameters.containsKey('table')) {
    final rawParam = uri.queryParameters['table']?.trim() ?? '';
    final parsed = int.tryParse(rawParam);
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  return null;
}

/// Lookup repository validating physical dining tables against `public.tables`.
abstract interface class TableRepository {
  Future<CafeTable?> findTableByNumber(int tableNumber);
}

/// Supabase-backed [TableRepository] querying `public.tables`.
class SupabaseTableRepository implements TableRepository {
  SupabaseTableRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<CafeTable?> findTableByNumber(int tableNumber) async {
    final byNumber = await _client
        .from('tables')
        .select('id, table_number, status')
        .eq('table_number', tableNumber)
        .maybeSingle();

    final row =
        byNumber ??
        await _client
            .from('tables')
            .select('id, table_number, status')
            .eq('id', tableNumber)
            .maybeSingle();

    if (row == null) {
      return null;
    }

    return CafeTable.fromJson(Map<String, dynamic>.from(row));
  }
}

/// In-memory [TableRepository] for local demo mode and unit/widget tests.
class FakeTableRepository implements TableRepository {
  FakeTableRepository({Map<int, CafeTable>? tables})
    : _tables =
          tables ??
          {
            for (var n = 1; n <= 30; n++)
              n: CafeTable(id: n, tableNumber: n, status: 'available'),
          };

  final Map<int, CafeTable> _tables;

  @override
  Future<CafeTable?> findTableByNumber(int tableNumber) async {
    return _tables[tableNumber];
  }
}

/// Provides the active [TableRepository] implementation.
final tableRepositoryProvider = Provider<TableRepository>((ref) {
  if (!Env.isConfigured) {
    return FakeTableRepository();
  }
  return SupabaseTableRepository(ref.watch(supabaseClientProvider));
});

/// Immutable state for the currently selected dining table.
@immutable
class TableState {
  const TableState({
    this.activeTable,
    this.isValidating = false,
    this.errorMessage,
  });

  final CafeTable? activeTable;
  final bool isValidating;
  final String? errorMessage;

  int? get tableNumber => activeTable?.tableNumber;
  int? get tableId => activeTable?.id;
  bool get hasTable => activeTable != null;

  TableState copyWith({
    CafeTable? activeTable,
    bool clearTable = false,
    bool? isValidating,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TableState(
      activeTable: clearTable ? null : (activeTable ?? this.activeTable),
      isValidating: isValidating ?? this.isValidating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Riverpod controller managing QR parsing and `public.tables` validation.
class TableController extends Notifier<TableState> {
  @override
  TableState build() => const TableState();

  /// Parses [rawQr] and validates the extracted table number.
  Future<bool> selectTableFromQr(String rawQr) async {
    final parsed = parseTableNumberFromQr(rawQr);
    if (parsed == null) {
      state = state.copyWith(
        isValidating: false,
        errorMessage: 'QR code tidak dikenali sebagai nomor meja valid.',
      );
      return false;
    }
    return selectTableByNumber(parsed);
  }

  /// Validates [tableNumber] against `TableRepository` and sets [activeTable].
  Future<bool> selectTableByNumber(int tableNumber) async {
    if (tableNumber <= 0) {
      state = state.copyWith(
        isValidating: false,
        errorMessage: 'Masukkan nomor meja valid.',
      );
      return false;
    }

    state = state.copyWith(isValidating: true, clearError: true);

    try {
      final table = await ref
          .read(tableRepositoryProvider)
          .findTableByNumber(tableNumber);
      if (table == null) {
        state = state.copyWith(
          isValidating: false,
          errorMessage: 'Meja #$tableNumber tidak ditemukan.',
        );
        return false;
      }

      state = state.copyWith(
        activeTable: table,
        isValidating: false,
        clearError: true,
      );
      return true;
    } catch (_) {
      state = state.copyWith(
        isValidating: false,
        errorMessage:
            'Gagal memvalidasi meja #$tableNumber. Periksa koneksi internet Anda.',
      );
      return false;
    }
  }

  /// Syncs the selected table when entering `/order?table=N` directly.
  Future<bool> syncTableFromRoute(int tableNumber) async {
    if (state.tableNumber == tableNumber) {
      return true;
    }
    return selectTableByNumber(tableNumber);
  }

  /// Clears the active table (NoTable mode).
  void clearTable() {
    state = state.copyWith(clearTable: true, clearError: true);
  }

  /// Clears any displayed table validation error.
  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

/// Provides [TableController] across Catalog and Cafe Info features.
final tableControllerProvider = NotifierProvider<TableController, TableState>(
  TableController.new,
);
