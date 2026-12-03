import '../../core/api/json_read.dart';
import 'install_day.dart';
import 'placement_status.dart';
import 'room.dart';

// One work in my exhibition: where it hangs and what its wall label says.
class Placement {
  const Placement({
    required this.id,
    required this.title,
    required this.room,
    required this.position,
    required this.installOn,
    this.artist,
    this.artworkId,
    this.imageUrl,
    this.label,
    this.hung = false,
  });

  factory Placement.fromJson(Map<String, dynamic> json) {
    final roomName = readField<String>(json, 'room');
    Room? room;
    for (final r in Room.values) {
      if (r.name == roomName) room = r;
    }
    if (room == null) {
      throw FormatException('field "room": unknown value $roomName');
    }

    return Placement(
      id: readField<String>(json, 'id'),
      title: readField<String>(json, 'title'),
      room: room,
      position: readField<num>(json, 'position').toInt(),
      installOn: dayOnly(DateTime.parse(readField<String>(json, 'installOn'))),
      artist: readField<String?>(json, 'artist'),
      artworkId: readField<num?>(json, 'artworkId')?.toInt(),
      imageUrl: readField<String?>(json, 'imageUrl'),
      label: readField<String?>(json, 'label'),
      hung: readField<bool>(json, 'hung'),
    );
  }

  final String id;
  final String title;
  final Room room;
  final int position;
  final DateTime installOn;
  final String? artist;
  final int? artworkId;
  final String? imageUrl;
  final String? label;
  final bool hung;

  PlacementStatus statusOn(DateTime now) {
    if (hung) return PlacementStatus.hung;
    final today = dayOnly(now);
    if (installOn == today) return PlacementStatus.today;
    if (installOn.isAfter(today)) return PlacementStatus.upcoming;
    return PlacementStatus.overdue;
  }

  PlacementStatus get status => statusOn(DateTime.now());

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'room': room.name,
      'position': position,
      'installOn': formatDay(installOn),
      'artist': artist,
      'artworkId': artworkId,
      'imageUrl': imageUrl,
      'label': label,
      'hung': hung,
    };
  }

  Placement copyWith({
    String? id,
    String? title,
    Room? room,
    int? position,
    DateTime? installOn,
    String? artist,
    int? artworkId,
    String? imageUrl,
    String? label,
    bool? hung,
  }) {
    return Placement(
      id: id ?? this.id,
      title: title ?? this.title,
      room: room ?? this.room,
      position: position ?? this.position,
      installOn: installOn ?? this.installOn,
      artist: artist ?? this.artist,
      artworkId: artworkId ?? this.artworkId,
      imageUrl: imageUrl ?? this.imageUrl,
      label: label ?? this.label,
      hung: hung ?? this.hung,
    );
  }
}
