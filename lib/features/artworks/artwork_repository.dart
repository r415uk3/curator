import 'artwork.dart';

typedef ArtworksResult = ({List<Artwork> items, bool fromCache});

abstract interface class ArtworkRepository {
  Future<ArtworksResult> search(String text, {String? type});
  Future<Artwork> getById(int id);
}
