import '../../core/api/api_exception.dart';
import 'placement.dart';
import 'room.dart';
import 'install_day.dart';
import 'placement_repository.dart';

class FakePlacementRepository implements PlacementRepository {
  FakePlacementRepository({
    List<Placement>? seed,
    this.error,
    this.delay = Duration.zero,
  }) : _items = List.of(seed ?? _demo());

  // set it and every call throws it; null means the fake works
  ApiException? error;
  final Duration delay;
  final List<Placement> _items;
  int _nextId = 100;

  static List<Placement> _demo() {
    final today = dayOnly(DateTime.now());
    return [
      Placement(
        id: '1',
        artworkId: 136510,
        imageUrl:
            'https://openaccess-cdn.clevelandart.org/1960.81/1960.81_web.jpg',
        title: 'Water Lilies (Agapanthus)',
        artist: 'Claude Monet (French, 1840–1926)',
        room: Room.entrance,
        position: 1,
        installOn: today,
        label: 'The first thing a visitor sees.',
      ),
      Placement(
        id: '2',
        artworkId: 92937,
        imageUrl: 'https://openaccess-cdn.clevelandart.org/1922.1133/1922.1133_web.jpg',
        title: "Stag at Sharkey's",
        artist: 'George Bellows (American, 1882–1925)',
        room: Room.gallery,
        position: 1,
        installOn: today.add(const Duration(days: 1)),
      ),
      Placement(
        id: '3',
        title: 'Study of a hand',
        artist: 'My own drawing',
        room: Room.annex,
        position: 1,
        installOn: today.subtract(const Duration(days: 1)),
        hung: true,
      ),
    ];
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final e = error;
    if (e != null) throw e;
  }

  @override
  Future<List<Placement>> getAll() async {
    await _wait();
    return List.of(_items);
  }

  @override
  Future<Placement> getById(String id) async {
    await _wait();
    for (final p in _items) {
      if (p.id == id) return p;
    }
    throw const NotFoundException();
  }

  @override
  Future<Placement> create(Placement draft) async {
    await _wait();
    final created = draft.copyWith(id: '${_nextId++}');
    _items.add(created);
    return created;
  }

  @override
  Future<Placement> update(Placement placement) async {
    await _wait();
    final index = _items.indexWhere((p) => p.id == placement.id);
    if (index == -1) throw const NotFoundException();
    _items[index] = placement;
    return placement;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final index = _items.indexWhere((p) => p.id == id);
    if (index == -1) throw const NotFoundException();
    _items.removeAt(index);
  }
}
