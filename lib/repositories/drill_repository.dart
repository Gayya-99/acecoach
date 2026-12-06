import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/drill.dart';
import '../services/firestore_paths.dart';
import 'cached_list.dart';

/// Reads the drill library from Firestore.
///
/// The library is small (20 drills), so the whole collection is loaded once
/// and searched/filtered on the phone. After the first load it is kept in the
/// Firestore cache, so the library also works offline.
class DrillRepository {
  DrillRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<CachedList<Drill>> watchDrills() => _db
      .collection(FirestorePaths.drills)
      .snapshots(includeMetadataChanges: true)
      .map((snap) => CachedList(
            snap.docs.map((d) => Drill.fromMap(d.id, d.data())).toList(),
            fromCache: snap.metadata.isFromCache,
          ));
}
