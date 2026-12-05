import 'package:curator/core/api/api_exception.dart';
import 'package:curator/features/exhibition/exhibition_model.dart';
import 'package:curator/features/exhibition/fake_placement_repository.dart';
import 'package:curator/features/exhibition/placement.dart';
import 'package:curator/features/exhibition/room.dart';
import 'package:flutter_test/flutter_test.dart';

final thinker = Placement(
  id: '1',
  title: 'The Thinker',
  room: Room.gallery,
  position: 2,
  installOn: DateTime(2026, 12, 9),
);

final lilies = Placement(
  id: '2',
  title: 'Water Lilies',
  room: Room.entrance,
  position: 1,
  installOn: DateTime(2026, 12, 8),
  hung: true,
);

void main() {
  test('load puts the placements into items', () async {
    final model = ExhibitionModel(
      FakePlacementRepository(seed: [thinker, lilies]),
    );

    await model.load();

    expect(model.loading, false);
    expect(model.error, null);
    expect(model.items.length, 2);
    expect(model.openCount, 1);
  });

  test('no connection becomes the error', () async {
    final model = ExhibitionModel(
      FakePlacementRepository(
        seed: [thinker],
        error: const NoConnectionException(),
      ),
    );

    await model.load();

    expect(model.error, isA<NoConnectionException>());
    expect(model.items, isEmpty);
  });

  test(
    'sorted follows the walk and does not change the server order',
    () async {
      final first = thinker.copyWith(id: '3', title: 'Wave', position: 1);
      final model = ExhibitionModel(
        FakePlacementRepository(seed: [thinker, lilies, first]),
      );
      await model.load();

      expect(
        [for (final p in model.sorted) p.title],
        ['Water Lilies', 'Wave', 'The Thinker'],
      );
      expect(
        [for (final p in model.items) p.title],
        ['The Thinker', 'Water Lilies', 'Wave'],
      );
    },
  );

  test('a place in a room can be taken only once', () async {
    final model = ExhibitionModel(FakePlacementRepository(seed: [thinker]));
    await model.load();

    expect(model.isTaken(Room.gallery, 2), true);
    expect(model.isTaken(Room.gallery, 3), false);
    expect(model.isTaken(Room.annex, 2), false);
    // editing the placement itself is not a clash
    expect(model.isTaken(Room.gallery, 2, exceptId: '1'), false);
  });

  test('the first free place skips the taken ones', () async {
    final first = thinker.copyWith(id: '3', position: 1);
    final model = ExhibitionModel(
      FakePlacementRepository(seed: [thinker, first]),
    );
    await model.load();

    expect(model.firstFreePlace(Room.gallery), 3);
    expect(model.firstFreePlace(Room.annex), 1);
  });

  test('a full room has no free place', () async {
    final model = ExhibitionModel(
      FakePlacementRepository(
        seed: [
          for (var place = 1; place <= 20; place++)
            thinker.copyWith(id: '$place', position: place),
        ],
      ),
    );
    await model.load();

    expect(model.firstFreePlace(Room.gallery), null);
  });

  test('add keeps the placement the server answered with', () async {
    final model = ExhibitionModel(FakePlacementRepository(seed: [thinker]));
    await model.load();

    final created = await model.add(lilies.copyWith(id: ''));

    expect(created.id, isNotEmpty);
    expect(model.items.last.id, created.id);
  });

  test('a failed delete leaves the placement in the list', () async {
    final repo = FakePlacementRepository(seed: [thinker]);
    final model = ExhibitionModel(repo);
    await model.load();
    repo.error = const NoConnectionException();

    await expectLater(model.remove('1'), throwsA(isA<NoConnectionException>()));

    expect(model.items.single.id, '1');
    expect(model.busyIds, isEmpty);
  });

  test('toggleHung saves the new value', () async {
    final model = ExhibitionModel(FakePlacementRepository(seed: [thinker]));
    await model.load();

    await model.toggleHung(thinker);

    expect(model.items.single.hung, true);
    expect(model.openCount, 0);
  });
}
