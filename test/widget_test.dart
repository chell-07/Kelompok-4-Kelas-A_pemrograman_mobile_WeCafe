import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/app.dart';

void main() {
  testWidgets('WeCafeApp boots with ProviderScope and AppTheme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: WeCafeApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WeCafe'), findsWidgets);
  });
}
