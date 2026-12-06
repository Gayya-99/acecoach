import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/skill.dart';
import '../repositories/user_repository.dart';
import '../services/auth_service.dart';

/// Holds the login state and the player's profile for the whole app.
///
/// Screens read [profile], [isSignedIn], [isBusy] and [errorMessage] and call
/// [login], [register], [logout], [resetPassword] and [updateProfile].
class AuthController extends ChangeNotifier {
  AuthController({AuthService? authService, UserRepository? users})
      : _auth = authService ?? AuthService(),
        _users = users ?? UserRepository() {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _auth;
  final UserRepository _users;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<AppUser?>? _profileSub;

  User? _user;
  AppUser? _profile;
  bool _starting = true;
  bool _busy = false;
  String? _error;

  bool get isStarting => _starting; // true until Firebase says who is signed in
  bool get isSignedIn => _user != null;
  bool get isBusy => _busy;
  String? get errorMessage => _error;
  String? get uid => _user?.uid;
  AppUser? get profile => _profile;

  void _onAuthChanged(User? user) {
    _user = user;
    _profileSub?.cancel();
    _profile = null;
    if (user == null) {
      _starting = false;
      notifyListeners();
      return;
    }
    _profileSub = _users.watchProfile(user.uid).listen(
      (p) {
        // If the profile is not available yet (e.g. first login offline),
        // show a basic one built from the login details.
        _profile = p ??
            AppUser(
              uid: user.uid,
              name: user.displayName ?? 'Player',
              email: user.email ?? '',
              level: Level.beginner,
              createdAt: DateTime.now(),
            );
        _starting = false;
        notifyListeners();
      },
      onError: (_) {
        _starting = false;
        notifyListeners();
      },
    );
  }

  Future<bool> login(String email, String password) =>
      _run(() => _auth.signIn(email, password));

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required Level level,
  }) =>
      _run(() async {
        final user = await _auth.register(name, email, password);
        await _users.createProfile(AppUser(
          uid: user.uid,
          name: name.trim(),
          email: email.trim().toLowerCase(),
          level: level,
          createdAt: DateTime.now(),
        ));
      });

  /// Returns null on success, or an error message.
  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordReset(email);
      return null;
    } catch (e) {
      return AuthService.messageFor(e);
    }
  }

  /// Saves name and level. Works offline: the change shows at once and is
  /// sent to Firestore when the phone is back online.
  void updateProfile({required String name, required Level level}) {
    final current = _profile;
    if (current == null) return;
    final updated = current.copyWith(name: name.trim(), level: level);
    _profile = updated;
    notifyListeners();
    _users.updateProfile(updated).catchError((Object e) {
      _error = 'Could not save your profile. Please try again.';
      notifyListeners();
    });
  }

  Future<void> logout() => _auth.signOut();

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      _error = AuthService.messageFor(e);
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
