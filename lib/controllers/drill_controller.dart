import '../models/drill.dart';
import '../models/skill.dart';
import '../repositories/cached_list.dart';
import '../repositories/drill_repository.dart';
import 'user_data_controller.dart';

/// State for the drill library: the drills, the search text and filters.
class DrillController extends UserDataController<Drill> {
  DrillController({DrillRepository? repository}) : _repo = repository ?? DrillRepository();

  final DrillRepository _repo;

  String _query = '';
  Skill? _skill; // null = all skills
  Set<Level> _levels = {}; // empty = all levels

  @override
  Stream<CachedList<Drill>> watch(String uid) => _repo.watchDrills();

  @override
  String get loadErrorMessage => 'Could not load the drill library. Check your connection and try again.';

  List<Drill> get all => items;
  String? get errorMessage => loadError;
  String get query => _query;
  Skill? get skill => _skill;
  Set<Level> get levels => _levels;
  bool get hasFilters => _query.isNotEmpty || _skill != null || _levels.isNotEmpty;

  /// Drills that match the search text and the selected filters,
  /// sorted by skill, then level, then title.
  List<Drill> get filtered {
    final q = _query.toLowerCase();
    return items.where((d) {
      if (_skill != null && d.skill != _skill) return false;
      if (_levels.isNotEmpty && !_levels.contains(d.level)) return false;
      if (q.isNotEmpty &&
          !d.title.toLowerCase().contains(q) &&
          !d.description.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        final bySkill = a.skill.index.compareTo(b.skill.index);
        if (bySkill != 0) return bySkill;
        final byLevel = a.level.index.compareTo(b.level.index);
        return byLevel != 0 ? byLevel : a.title.compareTo(b.title);
      });
  }

  Drill? byId(String? id) {
    if (id == null) return null;
    for (final d in items) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Drills for one skill, easiest first.
  List<Drill> forSkill(Skill skill) => items.where((d) => d.skill == skill).toList()
    ..sort((a, b) {
      final byLevel = a.level.index.compareTo(b.level.index);
      return byLevel != 0 ? byLevel : a.title.compareTo(b.title);
    });

  void setQuery(String value) {
    _query = value.trim();
    notifyListeners();
  }

  void setSkill(Skill? value) {
    _skill = value;
    notifyListeners();
  }

  void setLevels(Set<Level> value) {
    _levels = value;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _skill = null;
    _levels = {};
    notifyListeners();
  }
}
