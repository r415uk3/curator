import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'placement.dart';
import 'placement_repository.dart';

class HttpPlacementRepository implements PlacementRepository {
  HttpPlacementRepository(this._api, {required this.path});

  final ApiClient _api;
  final String path;

  Uri _uri([String? id]) {
    return Uri.https(_api.host, id == null ? path : '$path/$id');
  }

  @override
  Future<List<Placement>> getAll() async {
    final json = await _api.get(_uri());
    try {
      final list = json as List<dynamic>;
      return [
        for (final e in list) Placement.fromJson(e as Map<String, dynamic>),
      ];
    } on TypeError catch (e) {
      throw BadResponseException('placements: $e');
    } on FormatException catch (e) {
      throw BadResponseException('placements: ${e.message}');
    }
  }

  @override
  Future<Placement> getById(String id) async {
    return _parse(await _api.get(_uri(id)), 'placements/$id');
  }

  @override
  Future<Placement> create(Placement draft) async {
    // the server gives the id, so it is not sent
    final body = draft.toJson()..remove('id');
    return _parse(await _api.post(_uri(), body), 'create placement');
  }

  @override
  Future<Placement> update(Placement placement) async {
    final json = await _api.put(_uri(placement.id), placement.toJson());
    return _parse(json, 'update placement ${placement.id}');
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete(_uri(id));
  }

  Placement _parse(dynamic json, String resource) {
    try {
      return Placement.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('$resource: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$resource: ${e.message}');
    }
  }
}
