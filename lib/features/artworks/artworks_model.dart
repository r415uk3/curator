import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'artwork.dart';
import 'artwork_repository.dart';

class ArtworksModel extends ChangeNotifier {
  ArtworksModel(this._repo, {this.type});

  final ArtworkRepository _repo;

  List<Artwork> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;
  String query = '';
  String? type;

  // every load gets a number; an answer to an older load is ignored
  int _lastRequest = 0;

  Future<void> load() async {
    final request = ++_lastRequest;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.search(query, type: type);
      if (request != _lastRequest) return;
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      if (request != _lastRequest) return;
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> search(String text) {
    query = text.trim();
    return load();
  }

  Future<void> setType(String? value) {
    type = value;
    return load();
  }

  Future<Artwork> details(int id) {
    return _repo.getById(id);
  }
}
