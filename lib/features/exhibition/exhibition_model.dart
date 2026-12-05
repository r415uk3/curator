import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'placement.dart';
import 'room.dart';
import 'placement_repository.dart';
import 'placement_validators.dart';

class ExhibitionModel extends ChangeNotifier {
  ExhibitionModel(this._repo);

  final PlacementRepository _repo;

  List<Placement> items = const [];
  ApiException? error;
  bool loading = false;

  // ids of the placements that have a request in flight
  final Set<String> busyIds = {};

  // a new list in the order of the walk; the server order in [items] is
  // not touched
  List<Placement> get sorted {
    final copy = List.of(items);
    copy.sort((a, b) {
      final byRoom = a.room.index.compareTo(b.room.index);
      if (byRoom != 0) return byRoom;
      return a.position.compareTo(b.position);
    });
    return copy;
  }

  // works that still have to be hung
  int get openCount => items.where((p) => !p.hung).length;

  // the rule: one work per position in a room
  bool isTaken(Room room, int position, {String? exceptId}) {
    for (final p in items) {
      if (p.id == exceptId) continue;
      if (p.room == room && p.position == position) return true;
    }
    return false;
  }

  // the lowest place of a room that no work has yet; null when it is full
  int? firstFreePlace(Room room) {
    for (var place = 1; place <= maxPosition; place++) {
      if (!isTaken(room, place)) return place;
    }
    return null;
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repo.getAll();
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  Future<Placement> add(Placement draft) async {
    final created = await _repo.create(draft);
    items = [...items, created];
    notifyListeners();
    return created;
  }

  Future<Placement> save(Placement placement) async {
    final saved = await _repo.update(placement);
    items = [
      for (final p in items)
        if (p.id == saved.id) saved else p,
    ];
    notifyListeners();
    return saved;
  }

  Future<void> toggleHung(Placement placement) async {
    if (busyIds.contains(placement.id)) return;
    busyIds.add(placement.id);
    notifyListeners();
    try {
      await save(placement.copyWith(hung: !placement.hung));
    } finally {
      busyIds.remove(placement.id);
      notifyListeners();
    }
  }

  Future<void> remove(String id) async {
    if (busyIds.contains(id)) return;
    busyIds.add(id);
    notifyListeners();
    try {
      await _repo.delete(id);
      items = [
        for (final p in items)
          if (p.id != id) p,
      ];
    } finally {
      busyIds.remove(id);
      notifyListeners();
    }
  }

  void clear() {
    items = const [];
    error = null;
    notifyListeners();
  }
}
