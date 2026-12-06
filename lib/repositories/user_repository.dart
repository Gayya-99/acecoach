import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../services/firestore_paths.dart';

/// Reads and writes the player's profile document (users/{uid}).
class UserRepository {
  UserRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) => _db.doc(FirestorePaths.user(uid));

  /// Live profile. Works offline from the local cache.
  Stream<AppUser?> watchProfile(String uid) => _doc(uid)
      .snapshots()
      .map((snap) => snap.exists ? AppUser.fromMap(snap.id, snap.data()!) : null);

  Future<void> createProfile(AppUser user) => _doc(user.uid).set(user.toMap());

  /// Saves name and level. The local copy changes at once (also offline);
  /// the returned Future completes when the server has the change.
  Future<void> updateProfile(AppUser user) =>
      _doc(user.uid).update({'name': user.name, 'level': user.level.name});
}
