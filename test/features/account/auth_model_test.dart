import 'package:flutter_test/flutter_test.dart';
import 'package:curator/core/api/api_exception.dart';
import 'package:curator/features/account/auth_model.dart';

import '../../fakes/fake_secure_store.dart';

void main() {
  test('login saves the token and sign out deletes it', () async {
    final store = FakeSecureStore();
    final auth = AuthModel(store, delay: Duration.zero);

    await auth.login('ali@kbtu.kz', 'long-enough');

    expect(auth.signedIn, true);
    expect(store.token, isNotNull);
    expect(auth.email, 'ali@kbtu.kz');

    await auth.logout();

    expect(auth.signedIn, false);
    expect(store.token, null);
  });

  test('a refused password is UnauthorizedException, nothing saved', () async {
    final store = FakeSecureStore();
    final auth = AuthModel(store, delay: Duration.zero);

    await expectLater(
      auth.login('ali@kbtu.kz', 'password'),
      throwsA(isA<UnauthorizedException>()),
    );

    expect(auth.signedIn, false);
    expect(store.token, null);
  });

  test('a stored token means signed in after a restart', () {
    final auth = AuthModel(FakeSecureStore(), token: 'tok_1');

    expect(auth.signedIn, true);
  });
}
