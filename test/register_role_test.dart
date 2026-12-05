import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:telegas/views/initial_pages/choose_app/choose_app_provider.dart';
import 'package:telegas/views/initial_pages/register/register_provider.dart';
import 'package:telegas/views/initial_pages/register/register_view.dart';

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
}
