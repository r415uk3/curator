import 'package:curator/core/storage/secure_store.dart';

class FakeSecureStore extends SecureStore {
  FakeSecureStore({this.token, this.email});

  String? token;
  String? email;

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveEmail(String email) async {
    this.email = email;
  }

  @override
  Future<String?> readEmail() async => email;

  @override
  Future<void> clear() async {
    token = null;
    email = null;
  }
}
