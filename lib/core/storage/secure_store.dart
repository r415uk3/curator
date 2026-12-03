import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  const SecureStore();

  final _storage = const FlutterSecureStorage();

  Future<void> saveToken(String token) async {
    await _storage.write(key: 'token', value: token);
  }

  Future<String?> readToken() async {
    try {
      return await _storage.read(key: 'token');
    } on PlatformException {
      return null;
    }
  }

  Future<void> saveEmail(String email) async {
    await _storage.write(key: 'email', value: email);
  }

  Future<String?> readEmail() async {
    try {
      return await _storage.read(key: 'email');
    } on PlatformException {
      return null;
    }
  }

  Future<void> clear() async {
    await _storage.delete(key: 'token');
    await _storage.delete(key: 'email');
  }
}
