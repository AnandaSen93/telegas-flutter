import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:telegas/shared/network/app_api.dart';
import 'package:telegas/views/initial_pages/choose_app/choose_app_provider.dart';
import 'package:telegas/views/initial_pages/otp_verification/email_verified_view.dart';
import 'package:telegas/views/initial_pages/otp_verification/otp_verification_view.dart';
import 'package:telegas/views/initial_pages/register/register_provider.dart';
import 'package:telegas/views/initial_pages/register/register_view.dart';

import 'support/fake_api_client.dart';

void main() {
  testWidgets('registration hides the Technician role', (tester) async {
    final chooseApp = ChooseAppProvider()
      ..selectApp(ChooseAppProvider.technicianApp);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: chooseApp),
          ChangeNotifierProvider(create: (_) => RegisterProvider()),
        ],
        child: const MaterialApp(home: RegisterView()),
      ),
    );

    await tester.ensureVisible(find.byKey(const Key('register-role')));
    await tester.tap(find.byKey(const Key('register-role')));
    await tester.pumpAndSettle();
    expect(find.text(ChooseAppProvider.technicianApp), findsNothing);
    expect(find.text(ChooseAppProvider.customerApp), findsOneWidget);
    await tester.tap(find.text(ChooseAppProvider.customerApp));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration verifies email before creating the account', (
    tester,
  ) async {
    final chooseApp = ChooseAppProvider()
      ..selectApp(ChooseAppProvider.partnerApp);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppApi>(create: (_) => AppApi(createFakeApiClient())),
          ChangeNotifierProvider.value(value: chooseApp),
          ChangeNotifierProvider(create: (_) => RegisterProvider()),
        ],
        child: const MaterialApp(home: RegisterView()),
      ),
    );

    await tester.enterText(find.byKey(const Key('register-name')), 'Test User');
    await tester.ensureVisible(find.byKey(const Key('register-gender')));
    await tester.tap(find.byKey(const Key('register-gender')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Female'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('register-email')),
      'test@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('register-mobile')),
      '+233200000000',
    );
    await tester.enterText(
      find.byKey(const Key('register-address')),
      '10 Test Street',
    );
    await tester.enterText(
      find.byKey(const Key('register-password')),
      'ValidPass123',
    );
    await tester.enterText(
      find.byKey(const Key('register-confirm-password')),
      'ValidPass123',
    );
    await tester.ensureVisible(find.byKey(const Key('register-partner-type')));
    await tester.tap(find.byKey(const Key('register-partner-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AGENT'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('register-terms')));
    await tester.tap(find.byKey(const Key('register-terms')));
    await tester.ensureVisible(find.byKey(const Key('register-submit')));
    await tester.tap(find.byKey(const Key('register-submit')));
    await tester.pumpAndSettle();
    expect(find.byType(OtpVerificationView), findsOneWidget);

    await tester.enterText(find.byKey(const Key('otp-code')), '654321');
    await tester.tap(find.text('Verify email'));
    await tester.pumpAndSettle();
    expect(
      find.text('That code is incorrect. Check it and try again.'),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const Key('otp-code')), '123456');
    await tester.tap(find.text('Verify email'));
    await tester.pumpAndSettle();
    expect(find.byType(EmailVerifiedView), findsOneWidget);
  });
}
