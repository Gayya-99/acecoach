import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/practice_session.dart';
import '../services/firestore_paths.dart';
import 'cached_list.dart';

/// CRUD for the practice log: users/{uid}/sessions/{sessionId}.
///
/// The write methods return as soon as Firestore has saved the change in
/// its local cache. Firestore sends it to the server when the phone is online.
class SessionRepository {
  SessionRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) => _db.collection(FirestorePaths.sessions(uid));

  /// READ: all sessions, newest first. includeMetadataChanges lets the app
  /// see when a change moves from "saved on phone" to "saved on server".
  Stream<CachedList<PracticeSession>> watch(String uid) => _col(uid)
      .orderBy('sessionDate', descending: true)
      .snapshots(includeMetadataChanges: true)
      .map((snap) => CachedList(
            snap.docs.map((d) => PracticeSession.fromMap(d.id, d.data())).toList(),
            fromCache: snap.metadata.isFromCache,
            pendingIds: {for (final d in snap.docs) if (d.metadata.hasPendingWrites) d.id},
          ));

  /// CREATE: the id is made on the phone (UUID), so this works offline.
  Future<void> create(String uid, PracticeSession s) => _col(uid).doc(s.id).set(s.toMap());

  /// UPDATE: [s] must already carry the new version number (old + 1).
  Future<void> update(String uid, PracticeSession s) => _col(uid).doc(s.id).update(s.toMap());

  /// DELETE
  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();
}
