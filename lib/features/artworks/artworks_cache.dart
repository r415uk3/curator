import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'artwork.dart';

class ArtworksCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/artworks.json');
  }

  Future<void> save(List<Artwork> artworks) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode([for (final m in artworks) m.toJson()]),
    );
  }

  Future<List<Artwork>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final list = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final e in list) Artwork.fromJson(e as Map<String, dynamic>),
      ];
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
