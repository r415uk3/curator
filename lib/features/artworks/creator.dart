import '../../core/api/json_read.dart';

// One entry of "creators": the artist, a workshop, a publisher.
class Creator {
  const Creator({required this.name, this.role});

  factory Creator.fromJson(Map<String, dynamic> json) {
    return Creator(
      name: readField<String>(json, 'description'),
      role: readField<String?>(json, 'role'),
    );
  }

  final String name;
  final String? role;

  Map<String, dynamic> toJson() {
    return {'description': name, 'role': role};
  }

  Creator copyWith({String? name, String? role}) {
    return Creator(name: name ?? this.name, role: role ?? this.role);
  }
}
