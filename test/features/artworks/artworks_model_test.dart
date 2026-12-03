import 'package:curator/core/api/api_exception.dart';
import 'package:curator/features/artworks/artworks_model.dart';
import 'package:curator/features/artworks/fake_artwork_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('load puts the artworks into items', () async {
    final model = ArtworksModel(FakeArtworkRepository());

    await model.load();

    expect(model.loading, false);
    expect(model.error, null);
    expect(model.items.length, FakeArtworkRepository.artworks.length);
  });

  test('no connection becomes the error, not a crash', () async {
    final model = ArtworksModel(
      FakeArtworkRepository(error: const NoConnectionException()),
    );

    await model.load();

    expect(model.loading, false);
    expect(model.error, isA<NoConnectionException>());
    expect(model.items, isEmpty);
  });

  test('search keeps only the matching artworks', () async {
    final model = ArtworksModel(FakeArtworkRepository());

    await model.search(' thinker ');

    expect(model.query, 'thinker');
    expect(model.items.single.title, 'The Thinker');
  });

  test('the type and the search text work together', () async {
    final model = ArtworksModel(FakeArtworkRepository());

    await model.setType('Painting');
    expect(model.items.length, 2);

    await model.search('stag');
    expect(model.items.single.title, "Stag at Sharkey's");
  });

  test('the answer to an older search is ignored', () async {
    final model = ArtworksModel(
      FakeArtworkRepository(delay: const Duration(milliseconds: 20)),
    );

    final first = model.search('thinker');
    final second = model.search('wave');
    await first;
    await second;

    expect(model.items.single.title, 'Wave');
  });
}
