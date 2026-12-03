import 'package:curator/features/artworks/artwork.dart';
import 'package:flutter_test/flutter_test.dart';

const liliesJson = <String, dynamic>{
  'id': 136510,
  'title': 'Water Lilies (Agapanthus)',
  'creators': [
    {'description': 'Claude Monet (French, 1840–1926)', 'role': 'artist'},
  ],
  'creation_date': 'c. 1915–26',
  'type': 'Painting',
  'technique': 'oil on canvas',
  'culture': ['France, late 19th century'],
  'images': {
    'web': {'url': 'https://openaccess-cdn.clevelandart.org/1960.81_web.jpg'},
  },
  'url': 'https://clevelandart.org/art/1960.81',
  'description': 'Monet painted his garden.',
  'did_you_know': null,
  'current_location': '222 Impressionism',
};

void main() {
  group('Artwork.fromJson', () {
    test('reads a full artwork with its nested parts', () {
      final artwork = Artwork.fromJson(liliesJson);

      expect(artwork.id, 136510);
      expect(artwork.type, 'Painting');
      expect(artwork.creators.single.role, 'artist');
      expect(artwork.artist, 'Claude Monet (French, 1840–1926)');
      expect(artwork.culture, 'France, late 19th century');
      expect(
        artwork.imageUrl,
        'https://openaccess-cdn.clevelandart.org/1960.81_web.jpg',
      );
      expect(artwork.didYouKnow, null);
      expect(artwork.onView, true);
    });

    test('reads an artwork with only an id and a title', () {
      final artwork = Artwork.fromJson(const {'id': 7, 'title': 'Untitled'});

      expect(artwork.title, 'Untitled');
      expect(artwork.creators, isEmpty);
      expect(artwork.artist, null);
      expect(artwork.imageUrl, null);
      expect(artwork.onView, false);
    });

    test('an id sent as text names the field', () {
      final broken = Map<String, dynamic>.of(liliesJson);
      broken['id'] = '136510';

      expect(
        () => Artwork.fromJson(broken),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('"id"'),
          ),
        ),
      );
    });

    test('toJson and fromJson round-trip', () {
      final artwork = Artwork.fromJson(liliesJson);
      final again = Artwork.fromJson(artwork.toJson());

      expect(again.id, artwork.id);
      expect(again.title, artwork.title);
      expect(again.artist, artwork.artist);
      expect(again.culture, artwork.culture);
      expect(again.imageUrl, artwork.imageUrl);
      expect(again.location, artwork.location);
    });
  });
}
