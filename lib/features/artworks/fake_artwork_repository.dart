import '../../core/api/api_exception.dart';
import 'artwork.dart';
import 'artwork_repository.dart';
import 'creator.dart';

class FakeArtworkRepository implements ArtworkRepository {
  FakeArtworkRepository({this.error, this.delay = Duration.zero});

  // set it and every call throws it; null means the fake works
  ApiException? error;
  final Duration delay;

  static const artworks = [
    Artwork(
      id: 136510,
      title: 'Water Lilies (Agapanthus)',
      creators: [
        Creator(name: 'Claude Monet (French, 1840–1926)', role: 'artist'),
      ],
      date: 'c. 1915–26',
      type: 'Painting',
      technique: 'oil on canvas',
      culture: 'France',
      imageUrl:
          'https://openaccess-cdn.clevelandart.org/1960.81/1960.81_web.jpg',
      page: 'https://clevelandart.org/art/1960.81',
      description:
          'Monet spent the last thirty years of his life painting '
          'the garden he designed at Giverny.',
      didYouKnow: 'Monet painted around 250 water lily compositions.',
      location: '222 Impressionism & Post-Impressionism',
    ),
    Artwork(
      id: 92937,
      title: "Stag at Sharkey's",
      creators: [
        Creator(name: 'George Bellows (American, 1882–1925)', role: 'artist'),
      ],
      date: '1909',
      type: 'Painting',
      technique: 'oil on canvas',
      culture: 'United States',
      imageUrl:
          'https://openaccess-cdn.clevelandart.org/1922.1133/1922.1133_web.jpg',
      page: 'https://clevelandart.org/art/1922.1133',
      description: 'Two boxers in a private club in New York.',
      location: '208 American Gilded Age and Realism',
    ),
    Artwork(
      id: 97797,
      title: 'The Thinker',
      creators: [
        Creator(name: 'Auguste Rodin (French, 1840–1917)', role: 'artist'),
      ],
      date: '1880–81',
      type: 'Sculpture',
      technique: 'bronze',
      culture: 'France',
      imageUrl:
          'https://openaccess-cdn.clevelandart.org/1917.42/1917.42_web.jpg',
      page: 'https://clevelandart.org/art/1917.42',
      description: 'One of fewer than ten casts made in Rodin\'s lifetime.',
      location: 'SE South Entrance',
    ),
    Artwork(
      id: 160078,
      title: 'Wave',
      creators: [
        Creator(name: 'Aristide Maillol (French, 1861–1944)', role: 'artist'),
      ],
      date: '1895–98',
      type: 'Print',
      technique: 'wood engraving',
      culture: 'France',
      imageUrl: 'https://openaccess-cdn.clevelandart.org/1997.5/1997.5_web.jpg',
      description: 'A wood engraving; the model was the artist\'s wife.',
    ),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final e = error;
    if (e != null) throw e;
  }

  @override
  Future<ArtworksResult> search(String text, {String? type}) async {
    await _wait();
    final wanted = text.toLowerCase();
    final found = <Artwork>[];
    for (final a in artworks) {
      if (type != null && a.type != type) continue;
      if (a.title.toLowerCase().contains(wanted)) found.add(a);
    }
    return (items: found, fromCache: false);
  }

  @override
  Future<Artwork> getById(int id) async {
    await _wait();
    for (final a in artworks) {
      if (a.id == id) return a;
    }
    throw const NotFoundException();
  }
}
