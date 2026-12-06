import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'utils/app_theme.dart';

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
    return MaterialApp(
      title: 'AceCoach',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.light,
      home: const _SetupCheckScreen(),
    );
  }
}

/// Temporary screen for the setup branch: shows that the app is connected
/// to Firebase. It is replaced by the login flow in feature/auth.
class _SetupCheckScreen extends StatelessWidget {
  const _SetupCheckScreen();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final projectId = Firebase.app().options.projectId;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sports_tennis, size: 72, color: scheme.primary),
              const SizedBox(height: 16),
              Text('AceCoach', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('Connected to Firebase project:\n$projectId', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
