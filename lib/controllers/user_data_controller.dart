import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../repositories/cached_list.dart';
import '../services/app_messenger.dart';

/// Shared logic for controllers that show a live Firestore list for the
/// signed-in player (drills, sessions, plans, quiz results).
///
/// Provider calls [bindUser] whenever the login changes. The controller then
/// starts listening to [watch] for that player and stops after logout.
abstract class UserDataController<T> extends ChangeNotifier {
  StreamSubscription<CachedList<T>>? _sub;
  String? _uid;
  bool _disposed = false;

  List<T> _items = const [];
  bool _loading = false;
  bool _fromCache = false;
  Set<String> _pendingIds = const {};
  String? _loadError;

  String? get uid => _uid;
  List<T> get items => _items;
  bool get isLoading => _loading;
  bool get fromCache => _fromCache;
  Set<String> get pendingIds => _pendingIds;
  bool get hasPendingWrites => _pendingIds.isNotEmpty;
  String? get loadError => _loadError;

  /// The Firestore query for this player's data.
  Stream<CachedList<T>> watch(String uid);

  /// Message shown when the data cannot be loaded at all.
  String get loadErrorMessage => 'Could not load your data. Check your connection.';

  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _items = const [];
    _pendingIds = const {};
    _loadError = null;
    _loading = uid != null;
    if (uid != null) {
      _sub = watch(uid).listen(
        (result) {
          _items = result.items;
          _fromCache = result.fromCache;
          _pendingIds = result.pendingIds;
          _loading = false;
          _loadError = null;
          onItemsChanged();
          notifyListeners();
        },
        onError: (Object e) {
          _loading = false;
          _loadError = loadErrorMessage;
          notifyListeners();
        },
      );
    }
    // bindUser runs while Provider is building, so listeners are told about
    // the change just after the current build finishes.
    Future.microtask(() {
      if (!_disposed) notifyListeners();
    });
  }

  /// Hook for subclasses that keep derived data.
  @protected
  void onItemsChanged() {}

  /// Runs a Firestore write without waiting for the server.
  ///
  /// Offline, the change is saved locally and appears on screen at once;
  /// Firestore sends it when the phone is back online. If the server later
  /// refuses it, Firestore undoes the local change and this shows why.
  @protected
  void write(Future<void> operation, {required String what}) {
    operation.catchError((Object e) {
      if (e is FirebaseException && e.code == 'permission-denied') {
        AppMessenger.error(
          'Could not save $what: it was changed on another device or the data was not valid. '
          'The latest saved version is shown.',
        );
      } else {
        AppMessenger.error('Could not save $what. Please try again.');
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
