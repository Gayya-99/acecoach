/// A list read from Firestore together with where it came from.
///
/// [fromCache] is true when the data was read from the phone's local copy
/// (offline, or before the server answered). [hasPendingWrites] is true when
/// some of the items include changes not yet sent to the server.
class CachedList<T> {
  const CachedList(this.items, {this.fromCache = false, this.hasPendingWrites = false});

  final List<T> items;
  final bool fromCache;
  final bool hasPendingWrites;
}
