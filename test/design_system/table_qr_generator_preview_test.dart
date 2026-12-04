import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:wecafe/core/models/cafe_table_model.dart';
import 'package:wecafe/design_system/preview/table_qr_generator_preview.dart';

void main() {
  testWidgets('generator shows a labeled QR for each table', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TableQrGeneratorPreview(
            tables: [
              CafeTableModel(
                id: 1,
                tableNumber: 5,
                status: CafeTableStatus.available,
                createdAt: DateTime.utc(2026),
              ),
              CafeTableModel(
                id: 2,
                tableNumber: 6,
                status: CafeTableStatus.occupied,
                createdAt: DateTime.utc(2026),
              ),
            ],
            isOffline: false,
            onBack: () {},
            onRetry: () {},
          ),
        ),
      ),
    );

    expect(find.text('MEJA 5'), findsOneWidget);
    expect(find.text('MEJA 6'), findsOneWidget);
    expect(find.byType(QrImageView), findsNWidgets(2));
    expect(find.text('Ekspor PNG'), findsNWidgets(2));
  });
}
