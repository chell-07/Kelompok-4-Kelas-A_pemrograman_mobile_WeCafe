import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';
import 'package:wecafe/design_system/preview/preview_models.dart';
import 'package:wecafe/design_system/widgets/touch_ripple_overlay.dart';

void main() {
  testWidgets('splash continues automatically after its loading animation', (
    tester,
  ) async {
    var continued = false;
    await tester.pumpWidget(
      MaterialApp(home: SplashPreview(onContinue: () => continued = true)),
    );

    await tester.pump(const Duration(milliseconds: 3300));
    expect(continued, isFalse);
    await tester.pump(const Duration(milliseconds: 200));
    expect(continued, isTrue);
    await tester.pump(const Duration(seconds: 1));
    expect(continued, isTrue);
  });

  testWidgets('global tap ripple does not block the button below', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TouchRippleOverlay(
            child: Center(
              child: ElevatedButton(
                onPressed: () => taps++,
                child: const Text('Tap'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tap'));
    expect(taps, 1);
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
  });

  testWidgets('cart sheet expands when swiped upward', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CartAndBillPreview(
            tableNumber: 1,
            items: const <PreviewCartItem>[],
            totalPrice: 0,
            isOffline: false,
            onTapTableBadge: () {},
            onBackToMenu: () {},
            onUpdateQuantity: (_, _) {},
            onUpdateNotes: (_, _) {},
            onPayNow: () {},
            onRetryOffline: () {},
          ),
        ),
      ),
    );

    final handle = find.byKey(const ValueKey('cart-sheet-handle'));
    final initialTop = tester.getTopLeft(handle).dy;
    await tester.dragFrom(tester.getCenter(handle), const Offset(0, -240));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(handle).dy, lessThan(initialTop));
  });
}
