// Reads one field and names it when the type is wrong.
T readField<T>(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('field "$key": expected $T, got ${value.runtimeType}');
}
