import '../../core/api/json_read.dart';
import 'creator.dart';

class Artwork {
  const Artwork({
    required this.id,
    required this.title,
    this.creators = const [],
    this.date,
    this.type,
    this.technique,
    this.culture,
    this.imageUrl,
    this.page,
    this.description,
    this.didYouKnow,
    this.location,
  });

  factory Artwork.fromJson(Map<String, dynamic> json) {
    final creators = readField<List<dynamic>?>(json, 'creators') ?? const [];
    final culture = readField<List<dynamic>?>(json, 'culture') ?? const [];

    return Artwork(
      id: readField<int>(json, 'id'),
      title: readField<String>(json, 'title'),
      creators: [
        for (final c in creators) Creator.fromJson(c as Map<String, dynamic>),
      ],
      date: readField<String?>(json, 'creation_date'),
      type: readField<String?>(json, 'type'),
      technique: readField<String?>(json, 'technique'),
      culture: culture.isEmpty ? null : culture.first as String,
      imageUrl: _webImage(json),
      page: readField<String?>(json, 'url'),
      description: readField<String?>(json, 'description'),
      didYouKnow: readField<String?>(json, 'did_you_know'),
      location: readField<String?>(json, 'current_location'),
    );
  }

  // the picture is two levels down: images → web → url
  static String? _webImage(Map<String, dynamic> json) {
    final images = readField<Map<String, dynamic>?>(json, 'images');
    if (images == null) return null;
    final web = readField<Map<String, dynamic>?>(images, 'web');
    if (web == null) return null;
    return readField<String?>(web, 'url');
  }

  final int id;
  final String title;
  final List<Creator> creators;
  final String? date;
  final String? type;
  final String? technique;
  final String? culture;
  final String? imageUrl;
  final String? page;
  final String? description;
  final String? didYouKnow;
  final String? location;

  String? get artist => creators.isEmpty ? null : creators.first.name;

  // the museum sends a gallery only for works that are on its walls now
  bool get onView => location != null;

  Map<String, dynamic> toJson() {
    final image = imageUrl;
    final from = culture;
    return {
      'id': id,
      'title': title,
      'creators': [for (final c in creators) c.toJson()],
      'creation_date': date,
      'type': type,
      'technique': technique,
      'culture': from == null ? <String>[] : [from],
      'images': image == null
          ? null
          : {
              'web': {'url': image},
            },
      'url': page,
      'description': description,
      'did_you_know': didYouKnow,
      'current_location': location,
    };
  }

  Artwork copyWith({
    int? id,
    String? title,
    List<Creator>? creators,
    String? date,
    String? type,
    String? technique,
    String? culture,
    String? imageUrl,
    String? page,
    String? description,
    String? didYouKnow,
    String? location,
  }) {
    return Artwork(
      id: id ?? this.id,
      title: title ?? this.title,
      creators: creators ?? this.creators,
      date: date ?? this.date,
      type: type ?? this.type,
      technique: technique ?? this.technique,
      culture: culture ?? this.culture,
      imageUrl: imageUrl ?? this.imageUrl,
      page: page ?? this.page,
      description: description ?? this.description,
      didYouKnow: didYouKnow ?? this.didYouKnow,
      location: location ?? this.location,
    );
  }
}
