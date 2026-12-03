import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wecafe/core/models/cafe_table_model.dart';
import 'package:wecafe/design_system/preview/customer_preview_views.dart';

void main() {
  testWidgets('only available tables can be selected', (tester) async {
    var selectedTableId = 0;
    final tables = [
      CafeTableModel(
        id: 1,
        tableNumber: 3,
        status: CafeTableStatus.available,
        createdAt: DateTime.utc(2026, 12, 4),
      ),
      CafeTableModel(
        id: 2,
        tableNumber: 4,
        status: CafeTableStatus.occupied,
        createdAt: DateTime.utc(2026, 12, 4),
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TableSelectionPreview(
            tables: tables,
            selectedTableId: null,
            isOffline: false,
            onSelectTable: (table) => selectedTableId = table.id,
            onBack: () {},
            onRetryOffline: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Meja 04'));
    expect(selectedTableId, 0);

    await tester.tap(find.text('Meja 03'));
    expect(selectedTableId, 1);
  });
}
