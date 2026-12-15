import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/training_plan.dart';
import '../services/firestore_paths.dart';
import 'cached_list.dart';

/// CRUD for training plans: users/{uid}/plans/{planId}.
///
/// Like the practice log, writes are saved in Firestore's local cache first,
/// so plans can be created and ticked off without internet.
class PlanRepository {
  PlanRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) => _db.collection(FirestorePaths.plans(uid));

  /// READ: all plans, latest start date first.
  Stream<CachedList<TrainingPlan>> watch(String uid) => _col(uid)
      .orderBy('startDate', descending: true)
      .snapshots(includeMetadataChanges: true)
      .map((snap) => CachedList(
            snap.docs.map((d) => TrainingPlan.fromMap(d.id, d.data())).toList(),
            fromCache: snap.metadata.isFromCache,
            pendingIds: {for (final d in snap.docs) if (d.metadata.hasPendingWrites) d.id},
          ));

  /// CREATE (id made on the phone, so it works offline).
  Future<void> create(String uid, TrainingPlan p) => _col(uid).doc(p.id).set(p.toMap());

  /// UPDATE: [p] must already carry the new version number (old + 1).
  Future<void> update(String uid, TrainingPlan p) => _col(uid).doc(p.id).update(p.toMap());

  /// DELETE
  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();
}
