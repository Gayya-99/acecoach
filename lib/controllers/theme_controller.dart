import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light / dark / system appearance. The choice is a setting of this device,
/// so it is saved on the phone (shared_preferences), not in Firestore.
class ThemeController extends ChangeNotifier {
  ThemeController() {
    _load();
  }

  static const _key = 'theme_mode';
  ThemeMode _mode = ThemeMode.light; // the app starts in light mode

  ThemeMode get mode => _mode;

  /// True when the screen is currently dark (also when following the system).
  bool isDark(BuildContext context) =>
      _mode == ThemeMode.dark ||
      (_mode == ThemeMode.system && MediaQuery.platformBrightnessOf(context) == Brightness.dark);

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    final mode = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
    if (mode != null && mode != _mode) {
      _mode = mode;
      notifyListeners();
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  /// Quick switch used by the sun/moon button in the app bar.
  void toggle(BuildContext context) => setMode(isDark(context) ? ThemeMode.light : ThemeMode.dark);
}
