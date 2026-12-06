import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/drill.dart';
import '../models/skill.dart';
import '../repositories/cached_list.dart';
import '../repositories/drill_repository.dart';

/// State for the drill library: the drills, the search text and filters.
class DrillController extends ChangeNotifier {
  DrillController({DrillRepository? repository}) : _repo = repository ?? DrillRepository();

  final DrillRepository _repo;
  StreamSubscription<CachedList<Drill>>? _sub;
  String? _uid;
  bool _disposed = false;

  List<Drill> _drills = const [];
  bool _loading = false;
  bool _fromCache = false;
  String? _error;

  String _query = '';
  Skill? _skill; // null = all skills
  Set<Level> _levels = {}; // empty = all levels

  bool get isLoading => _loading;
  bool get fromCache => _fromCache;
  String? get errorMessage => _error;
  String get query => _query;
  Skill? get skill => _skill;
  Set<Level> get levels => _levels;
  List<Drill> get all => _drills;
  bool get hasFilters => _query.isNotEmpty || _skill != null || _levels.isNotEmpty;

  /// Drills that match the search text and the selected filters,
  /// sorted by skill, then level, then title.
  List<Drill> get filtered {
    final q = _query.toLowerCase();
    final list = _drills.where((d) {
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
    return list;
  }

  Drill? byId(String? id) {
    if (id == null) return null;
    for (final d in _drills) {
      if (d.id == id) return d;
    }
    return null;
  }

  List<Drill> forSkill(Skill skill) => _drills.where((d) => d.skill == skill).toList()
    ..sort((a, b) => a.level.index.compareTo(b.level.index));

  /// Called by Provider whenever the login changes: start reading drills
  /// after login (the security rules require it), stop after logout.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _drills = const [];
    _error = null;
    _loading = uid != null;
    if (uid != null) {
      _sub = _repo.watchDrills().listen(
        (result) {
          _drills = result.items;
          _fromCache = result.fromCache;
          _loading = false;
          _error = null;
          notifyListeners();
        },
        onError: (Object e) {
          _loading = false;
          _error = 'Could not load the drill library. Check your connection and try again.';
          notifyListeners();
        },
      );
    }
    // bindUser runs while Provider is building, so listeners are told
    // about the change just after the current build finishes.
    Future.microtask(() {
      if (!_disposed) notifyListeners();
    });
  }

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

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
