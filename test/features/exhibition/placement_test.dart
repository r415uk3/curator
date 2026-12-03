import 'package:curator/features/exhibition/placement.dart';
import 'package:curator/features/exhibition/placement_status.dart';
import 'package:curator/features/exhibition/room.dart';
import 'package:flutter_test/flutter_test.dart';

const placementJson = <String, dynamic>{
  'id': '7',
  'title': 'The Thinker',
  'room': 'gallery',
  'position': 4,
  'installOn': '2026-12-08',
  'artist': 'Auguste Rodin',
  'artworkId': 97797,
  'imageUrl': null,
  'label': 'Bronze, cast in 1916.',
  'hung': false,
};

void main() {
  group('Placement.fromJson', () {
    test('reads a valid placement', () {
      final placement = Placement.fromJson(placementJson);

      expect(placement.id, '7');
      expect(placement.room, Room.gallery);
      expect(placement.position, 4);
      expect(placement.installOn, DateTime(2026, 12, 8));
      expect(placement.artworkId, 97797);
      expect(placement.imageUrl, null);
      expect(placement.hung, false);
    });

    test('a position sent as 4.0 is still 4', () {
      final json = Map<String, dynamic>.of(placementJson);
      json['position'] = 4.0;

      expect(Placement.fromJson(json).position, 4);
    });

    test('a position sent as text names the field', () {
      final json = Map<String, dynamic>.of(placementJson);
      json['position'] = 'four';

      expect(
        () => Placement.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('position'),
          ),
        ),
      );
    });

    test('an unknown room is a FormatException', () {
      final json = Map<String, dynamic>.of(placementJson);
      json['room'] = 'garden';

      expect(() => Placement.fromJson(json), throwsFormatException);
    });

    test('toJson and fromJson round-trip', () {
      final placement = Placement.fromJson(placementJson);

      expect(placement.toJson(), placementJson);
    });
  });

  group('Placement.statusOn', () {
    final placement = Placement.fromJson(placementJson);

    test('the install day is today, whatever the hour', () {
      expect(
        placement.statusOn(DateTime(2026, 12, 8, 23, 59)),
        PlacementStatus.today,
      );
    });

    test('before the day is upcoming, after it is overdue', () {
      expect(
        placement.statusOn(DateTime(2026, 12, 7)),
        PlacementStatus.upcoming,
      );
      expect(
        placement.statusOn(DateTime(2026, 12, 9)),
        PlacementStatus.overdue,
      );
    });

    test('a hung work is hung even when its day has passed', () {
      final hung = placement.copyWith(hung: true);

      expect(hung.statusOn(DateTime(2026, 12, 20)), PlacementStatus.hung);
    });
  });
}
