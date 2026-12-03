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
}
