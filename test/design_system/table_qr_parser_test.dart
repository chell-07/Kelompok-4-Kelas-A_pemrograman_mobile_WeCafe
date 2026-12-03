import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';

void main() {
  group('parseTableNumberFromQr', () {
    test('parses a positive table number and trims whitespace', () {
      expect(parseTableNumberFromQr(' 23 '), 23);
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
