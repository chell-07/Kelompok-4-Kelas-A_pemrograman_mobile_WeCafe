import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/design_system/preview/staff_preview_views.dart';

void main() {
  testWidgets('admin dashboard opens staff workspaces and table QR generator', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var cashierOpened = false;
    var kitchenOpened = false;
    var tableQrGeneratorOpened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdminDashboardPreview(
            orders: const [],
            isOffline: false,
            onOpenCashier: () => cashierOpened = true,
            onOpenKitchen: () => kitchenOpened = true,
            onOpenTableQrGenerator: () => tableQrGeneratorOpened = true,
            onLogout: () {},
            onRetryOffline: () {},
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Kasir'));
    await tester.tap(find.text('Kasir'));
    await tester.pump();
    expect(cashierOpened, isTrue);

    await tester.ensureVisible(find.text('Kitchen'));
    await tester.tap(find.text('Kitchen'));
    await tester.pump();
    expect(kitchenOpened, isTrue);

    await tester.ensureVisible(find.text('QR Meja'));
    await tester.tap(find.text('QR Meja'));
    await tester.pump();
    expect(tableQrGeneratorOpened, isTrue);
  });
}
