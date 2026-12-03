import 'dart:io';

import 'package:curator/core/api/api_client.dart';
import 'package:curator/core/api/api_exception.dart';
import 'package:curator/features/artworks/fake_artwork_repository.dart';
import 'package:curator/features/artworks/http_artwork_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../fakes/fake_artworks_cache.dart';

HttpArtworkRepository repoWith(MockClient client, FakeArtworksCache cache) {
  return HttpArtworkRepository(
    ApiClient(client, host: 'openaccess-api.clevelandart.org'),
    cache,
  );
}

void main() {
  test('search sends the text and the type, and saves the answer', () async {
    Uri? asked;
    final cache = FakeArtworksCache();
    final repo = repoWith(
      MockClient((request) async {
        asked = request.url;
        return http.Response('{"data":[{"id":1,"title":"Lion"}]}', 200);
      }),
      cache,
    );

    final result = await repo.search('lion', type: 'Sculpture');

    expect(asked?.path, '/api/artworks/');
    expect(asked?.queryParameters['q'], 'lion');
    expect(asked?.queryParameters['type'], 'Sculpture');
    expect(asked?.queryParameters['has_image'], '1');
    expect(result.items.single.title, 'Lion');
    expect(result.fromCache, false);
    expect(cache.saved?.length, 1);
  });

  test('an empty search with no type sends neither of them', () async {
    Uri? asked;
    final repo = repoWith(
      MockClient((request) async {
        asked = request.url;
        return http.Response('{"data":[]}', 200);
      }),
      FakeArtworksCache(),
    );

    final result = await repo.search('');

    expect(asked?.queryParameters.containsKey('q'), false);
    expect(asked?.queryParameters.containsKey('type'), false);
    expect(result.items, isEmpty);
  });

  test('no connection with a cache → the saved list and the flag', () async {
    final repo = repoWith(
      MockClient((request) async => throw const SocketException('down')),
      FakeArtworksCache(saved: FakeArtworkRepository.artworks),
    );

    final result = await repo.search('');

    expect(result.fromCache, true);
    expect(result.items.length, FakeArtworkRepository.artworks.length);
  });

  test('no connection and no cache → NoConnectionException', () async {
    final repo = repoWith(
      MockClient((request) async => throw const SocketException('down')),
      FakeArtworksCache(),
    );

    await expectLater(repo.search(''), throwsA(isA<NoConnectionException>()));
  });

  test('a wrong type → BadResponseException with resource and field', () async {
    final repo = repoWith(
      MockClient(
        (request) async =>
            http.Response('{"data":{"id":7,"title":["Lion"]}}', 200),
      ),
      FakeArtworksCache(),
    );

    await expectLater(
      repo.getById(7),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(contains('artworks/7'), contains('title')),
        ),
      ),
    );
  });

  test('getById asks for the id and a 404 is NotFoundException', () async {
    Uri? asked;
    final repo = repoWith(
      MockClient((request) async {
        asked = request.url;
        return http.Response('{"detail":"Artwork not found"}', 404);
      }),
      FakeArtworksCache(),
    );

    await expectLater(repo.getById(1), throwsA(isA<NotFoundException>()));
    expect(asked?.path, '/api/artworks/1');
  });
}
