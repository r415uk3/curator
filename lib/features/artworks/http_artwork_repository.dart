import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'artwork.dart';
import 'artwork_repository.dart';
import 'artworks_cache.dart';

class HttpArtworkRepository implements ArtworkRepository {
  HttpArtworkRepository(this._api, this._cache);

  final ApiClient _api;
  final ArtworksCache _cache;

  static const _path = '/api/artworks';
  static const _pageSize = 30;

  // ask only for what Artwork.fromJson reads
  static const _fields =
      'id,title,creators,creation_date,type,technique,culture,images,url,'
      'description,did_you_know,current_location';

  @override
  Future<ArtworksResult> search(String text, {String? type}) async {
    try {
      final fresh = await _fetch(text, type);
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<Artwork>> _fetch(String text, String? type) async {
    final uri = Uri.https(_api.host, '$_path/', {
      if (text.isNotEmpty) 'q': text,
      'type': ?type,
      'has_image': '1',
      'limit': '$_pageSize',
      'fields': _fields,
    });
    final json = await _api.get(uri);
    return _parse('artworks', () {
      final list = (json as Map<String, dynamic>)['data'] as List<dynamic>;
      return [
        for (final e in list) Artwork.fromJson(e as Map<String, dynamic>),
      ];
    });
  }

  @override
  Future<Artwork> getById(int id) async {
    final uri = Uri.https(_api.host, '$_path/$id', {'fields': _fields});
    final json = await _api.get(uri);
    return _parse('artworks/$id', () {
      final data = (json as Map<String, dynamic>)['data'];
      return Artwork.fromJson(data as Map<String, dynamic>);
    });
  }

  // a wrong shape or a wrong type becomes one exception that names the place
  T _parse<T>(String resource, T Function() read) {
    try {
      return read();
    } on TypeError catch (e) {
      throw BadResponseException('$resource: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$resource: ${e.message}');
    }
  }
}
