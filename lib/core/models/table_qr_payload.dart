import 'dart:convert';

class TableQrPayload {
  const TableQrPayload({this.tableId, required this.tableNumber});

  final int? tableId;
  final int tableNumber;

  String toQrValue() {
    if (tableId == null || tableId! <= 0 || tableNumber <= 0) {
      throw ArgumentError('A QR payload needs a positive table ID and number.');
    }
    return jsonEncode({
      'app': 'resto_order',
      'table_id': tableId,
      'table_number': tableNumber,
    });
  }

  static TableQrPayload? tryParse(String value) {
    final trimmedValue = value.trim();
    final legacyNumber = int.tryParse(trimmedValue);
    if (legacyNumber != null && legacyNumber > 0) {
      return TableQrPayload(tableNumber: legacyNumber);
    }

    Object? decoded;
    try {
      decoded = jsonDecode(trimmedValue);
    } on FormatException {
      return null;
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['app'] != 'resto_order' ||
        decoded['table_id'] is! int ||
        decoded['table_number'] is! int) {
      return null;
    }

    final tableId = decoded['table_id'] as int;
    final tableNumber = decoded['table_number'] as int;
    if (tableId <= 0 || tableNumber <= 0) return null;

    return TableQrPayload(tableId: tableId, tableNumber: tableNumber);
  }
}
