import 'package:curator/features/artworks/artwork.dart';
import 'package:curator/features/artworks/artworks_cache.dart';

class FakeArtworksCache extends ArtworksCache {
  FakeArtworksCache({this.saved});

  List<Artwork>? saved;

  @override
  Future<void> save(List<Artwork> artworks) async {
    saved = artworks;
  }

  @override
  Future<List<Artwork>?> load() async => saved;
}
