import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/network/auth_session_provider.dart';
import '../../../shared/network/authenticated_home.dart';
import '../login/login_view.dart';
import '../onboarding/onboarding_view.dart';
import 'app_flow_provider.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    unawaited(_restoreAndStart());
  }

  Future<void> _restoreAndStart() async {
    final authSession = context.read<AuthSessionProvider>();
    await authSession.restore();
    if (!mounted || authSession.restoreError != null) {
      return;
    }

    context.read<AppFlowProvider>().startSplashTimer(
      onComplete: () {
        if (!mounted) return;

        final session = authSession.session;
        final destination = session == null
            ? const OnboardingView()
            : authenticatedHomeFor(session) ?? const LoginView();
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute<void>(builder: (_) => destination));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final restoreError = context.watch<AuthSessionProvider>().restoreError;
    if (restoreError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(restoreError, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _restoreAndStart,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const Scaffold(
      body: SizedBox.expand(
        child: Image(
          image: AssetImage('assets/images/splash.png'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
