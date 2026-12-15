import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../widgets/tennis_ball_logo.dart';
import '../home_shell.dart';
import '../onboarding/onboarding_screen.dart';
import 'login_screen.dart';

/// Decides what to show at the start: a splash screen while Firebase checks
/// for a saved login, then the app (signed in) or the login screen.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (auth.isStarting) return const _SplashScreen();
    return auth.isSignedIn ? const _OnboardingGate() : const LoginScreen();
  }
}

/// Shows the "how to use" slider the first time someone uses the app on
/// this phone, then the main app.
class _OnboardingGate extends StatefulWidget {
  const _OnboardingGate();

  @override
  State<_OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<_OnboardingGate> {
  bool? _seen; // null while reading the saved flag

  @override
  void initState() {
    super.initState();
    OnboardingScreen.hasBeenSeen().then((seen) {
      if (mounted) setState(() => _seen = seen);
    });
  }

  void _finish() {
    OnboardingScreen.markSeen();
    setState(() => _seen = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_seen == null) return const _SplashScreen();
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _seen! ? const HomeShell() : OnboardingScreen(onDone: _finish),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TennisBallLogo(size: 88, spinning: true),
            const SizedBox(height: 20),
            Text('AceCoach', style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}
