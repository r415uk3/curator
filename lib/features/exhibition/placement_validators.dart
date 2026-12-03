const maxPosition = 20;

String? validateTitle(String? value) {
  if ((value ?? '').trim().length < 2) {
    return 'Name the work';
  }
  return null;
}

String? validatePosition(String? value) {
  final n = int.tryParse((value ?? '').trim());
  if (n == null) return 'Enter a number';
  if (n < 1 || n > maxPosition) return 'From 1 to $maxPosition';
  return null;
}
