import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../../widgets/tennis_ball_logo.dart';
import '../home_shell.dart';
import 'login_screen.dart';

/// Decides what to show at the start: a splash screen while Firebase checks
/// for a saved login, then the app (signed in) or the login screen.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (auth.isStarting) return const _SplashScreen();
    return auth.isSignedIn ? const HomeShell() : const LoginScreen();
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
