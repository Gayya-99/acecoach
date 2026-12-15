import 'package:flutter/material.dart';

/// Shows short messages (SnackBars) from anywhere, including controllers.
///
/// Writes made offline can fail later, after the screen that made them has
/// closed, so the error is shown through the app-wide ScaffoldMessenger.
class AppMessenger {
  AppMessenger._();

  static final key = GlobalKey<ScaffoldMessengerState>();

  static void show(String message, {SnackBarAction? action}) {
    final messenger = key.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  static void error(String message) {
    final messenger = key.currentState;
    if (messenger == null) return;
    final scheme = Theme.of(messenger.context).colorScheme;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message, style: TextStyle(color: scheme.onErrorContainer)),
        backgroundColor: scheme.errorContainer,
        duration: const Duration(seconds: 6),
      ));
  }
}
