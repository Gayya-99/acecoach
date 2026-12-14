/// A list read from Firestore together with where it came from.
///
/// [fromCache] is true when the data was read from the phone's local copy
/// (offline, or before the server answered). [pendingIds] holds the ids of
/// items with changes that have not reached the server yet.
class CachedList<T> {
  const CachedList(this.items, {this.fromCache = false, this.pendingIds = const {}});

  final List<T> items;
  final bool fromCache;
  final Set<String> pendingIds;

  bool get hasPendingWrites => pendingIds.isNotEmpty;
}
