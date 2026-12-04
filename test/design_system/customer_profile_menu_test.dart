import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wecafe/design_system/preview/customer_preview_views.dart';

void main() {
  testWidgets('signed-in profile opens history and logout options', (
    tester,
  ) async {
    var historyOpened = false;
    var loggedOut = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerProfileMenuButton(
            loggedInEmail: 'customer@example.com',
            onOpenAuth: () {},
            onOpenHistory: () => historyOpened = true,
            onLogout: () => loggedOut = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('customer@example.com'));
    await tester.pumpAndSettle();

    expect(find.text('Histori'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);

    await tester.tap(find.text('Histori'));
    await tester.pumpAndSettle();
    expect(historyOpened, isTrue);
    expect(loggedOut, isFalse);

    await tester.tap(find.byTooltip('customer@example.com'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(loggedOut, isTrue);
  });

  testWidgets('guest profile opens authentication without showing menu', (
    tester,
  ) async {
    var authOpened = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerProfileMenuButton(
            loggedInEmail: null,
            onOpenAuth: () => authOpened = true,
            onOpenHistory: () {},
            onLogout: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Login with email'));
    await tester.pumpAndSettle();

    expect(authOpened, isTrue);
    expect(find.text('Histori'), findsNothing);
    expect(find.text('Log out'), findsNothing);
  });
}
