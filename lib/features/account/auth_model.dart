import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(
    this._store, {
    String? token,
    this.email,
    this.delay = const Duration(seconds: 1),
  }) {
    _token = token;
  }

  final SecureStore _store;
  final Duration delay;
  String? _token;
  String? email;

  bool get signedIn => _token != null;

  // A fake sign-in: there is no auth server in this lab. It waits like a
  // server and refuses one password, so the error path can be shown.
  Future<void> login(String email, String password) async {
    await Future<void>.delayed(delay);
    if (password == 'password') {
      throw const UnauthorizedException();
    }
    final token = 'tok_${email.hashCode}';
    await _store.saveToken(token);
    await _store.saveEmail(email);
    _token = token;
    this.email = email;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    email = null;
    notifyListeners();
  }
}
