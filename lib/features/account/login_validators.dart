String? validateEmail(String? value) {
  final text = (value ?? '').trim();
  final at = text.indexOf('@');
  if (at < 1 || text.indexOf('.', at) == -1) {
    return 'Email looks wrong';
  }
  return null;
}

String? validatePassword(String? value) {
  if ((value ?? '').length < 8) {
    return 'At least 8 characters';
  }
  return null;
}
