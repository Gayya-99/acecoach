import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/connectivity_controller.dart';
import 'controllers/drill_controller.dart';
import 'controllers/plan_controller.dart';
import 'controllers/quiz_controller.dart';
import 'controllers/session_controller.dart';
import 'controllers/theme_controller.dart';
import 'firebase_options.dart';
import 'services/app_messenger.dart';
import 'utils/app_theme.dart';
import 'views/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Connect to the Firebase project created with `flutterfire configure`.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // OFFLINE MODE: Firestore keeps a local copy (cache) of every document the
  // app reads, and queues every write made without internet. When the phone
  // is back online, the queued writes are sent to the server automatically.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(const AceCoachApp());
}

class AceCoachApp extends StatelessWidget {
  const AceCoachApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => ConnectivityController()),
        ChangeNotifierProvider(create: (_) => AuthController()),
        // Each data controller follows the login: it starts reading the
        // signed-in player's data after login and clears it after logout.
        ChangeNotifierProxyProvider<AuthController, DrillController>(
          create: (_) => DrillController(),
          update: (_, auth, drills) => drills!..bindUser(auth.uid),
        ),
        ChangeNotifierProxyProvider<AuthController, SessionController>(
          create: (_) => SessionController(),
          update: (_, auth, sessions) => sessions!..bindUser(auth.uid),
        ),
        ChangeNotifierProxyProvider<AuthController, PlanController>(
          create: (_) => PlanController(),
          update: (_, auth, plans) => plans!..bindUser(auth.uid),
        ),
        // The quiz uses the REST API, so it also needs to know when the
        // phone is back online (to upload results saved offline).
        ChangeNotifierProxyProvider2<AuthController, ConnectivityController, QuizController>(
          create: (_) => QuizController(),
          update: (_, auth, net, quiz) => quiz!
            ..bindUser(auth.uid)
            ..setOnline(net.isOnline),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) => MaterialApp(
          title: 'AceCoach',
          scaffoldMessengerKey: AppMessenger.key,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: theme.mode,
          // Respect the phone's text size setting, but within limits so the
          // layouts do not break with very small or very large fonts.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: MediaQuery.textScalerOf(context).clamp(minScaleFactor: 0.9, maxScaleFactor: 1.25),
            ),
            child: child!,
          ),
          home: const AuthGate(),
        ),
      ),
    );
  }
}
