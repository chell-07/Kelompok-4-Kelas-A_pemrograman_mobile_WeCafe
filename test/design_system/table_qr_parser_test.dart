import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/core/models/table_qr_payload.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';

void main() {
  group('parseTableNumberFromQr', () {
    test('parses a positive table number and trims whitespace', () {
      expect(parseTableNumberFromQr(' 23 '), 23);
    });

    test('parses a structured table QR and preserves its table ID', () {
      final payload = TableQrPayload.tryParse(
        '{"app":"resto_order","table_id":1,"table_number":5}',
      );

      expect(payload?.tableId, 1);
      expect(payload?.tableNumber, 5);
      expect(
        TableQrPayload(tableId: 1, tableNumber: 5).toQrValue(),
        '{"app":"resto_order","table_id":1,"table_number":5}',
      );
      expect(
        parseTableNumberFromQr(
          '{"app":"resto_order","table_id":1,"table_number":5}',
        ),
        5,
      );
    });

    test('rejects invalid structured table QR values', () {
      expect(
        TableQrPayload.tryParse(
          '{"app":"other","table_id":1,"table_number":5}',
        ),
        isNull,
      );
      expect(
        TableQrPayload.tryParse(
          '{"app":"resto_order","table_id":0,"table_number":5}',
        ),
        isNull,
      );
      expect(
        TableQrPayload.tryParse(
          '{"app":"resto_order","table_id":1,"table_number":0}',
        ),
        isNull,
      );
    });

    test('rejects non-numeric and non-positive values', () {
      expect(parseTableNumberFromQr('table 23'), isNull);
      expect(parseTableNumberFromQr('0'), isNull);
      expect(parseTableNumberFromQr('-2'), isNull);
    });
  });

  group('isQrisPaymentPayload', () {
    test('accepts a valid Indonesian EMV QRIS payload', () {
      expect(isQrisPaymentPayload(_qrisPayload()), isTrue);
    });

    test('rejects non-QRIS and malformed payloads', () {
      expect(isQrisPaymentPayload('23'), isFalse);
      expect(isQrisPaymentPayload('00xx'), isFalse);
      expect(
        isQrisPaymentPayload(_qrisPayload(merchantGui: 'ID.CO.OTHER.WWW')),
        isFalse,
      );
      expect(isQrisPaymentPayload(_qrisPayload(currency: '840')), isFalse);
    });
  });
}

String _qrisPayload({
  String merchantGui = 'ID.CO.QRIS.WWW',
  String currency = '360',
}) {
  String field(String tag, String value) =>
      '$tag${value.length.toString().padLeft(2, '0')}$value';

  final merchantAccount =
      '${field('00', merchantGui)}${field('01', 'merchant-id')}';
  return [
    field('00', '01'),
    field('01', '11'),
    field('26', merchantAccount),
    field('52', '5812'),
    field('53', currency),
    field('58', 'ID'),
    field('59', 'WECAFE'),
    field('60', 'MAKASSAR'),
    '6304A1B2',
  ].join();
}
