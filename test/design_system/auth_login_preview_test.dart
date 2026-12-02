import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib/design_system/preview/customer_preview_views.dart';
import 'package:lib/design_system/preview/preview_models.dart';

void main() {
  testWidgets('sign-up form submits username, email, and password', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? submittedUsername;
    String? submittedEmail;
    String? submittedPassword;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthLoginPreview(
            isOffline: false,
            currentEmail: null,
            currentRole: PreviewUserRole.customer,
            onAuthenticate: (email, password) async =>
                PreviewAuthResult.success(
                  role: PreviewUserRole.customer,
                  email: email,
                ),
            onRegister: (username, email, password) async {
              submittedUsername = username;
              submittedEmail = email;
              submittedPassword = password;
              return PreviewAuthResult.success(
                role: PreviewUserRole.customer,
                email: email,
              );
            },
            onBackToEntry: () {},
            onRetryOffline: () {},
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Sign up here'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign up here'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(3));

    await tester.enterText(find.byType(TextField).at(0), 'Rina');
    await tester.enterText(find.byType(TextField).at(1), 'rina@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'safe-password');
    await tester.tap(find.text('SIGN UP'));
    await tester.pumpAndSettle();

    expect(submittedUsername, 'Rina');
    expect(submittedEmail, 'rina@example.com');
    expect(submittedPassword, 'safe-password');
  });
}
