import 'package:flutter_test/flutter_test.dart';
import 'package:curator/features/account/login_validators.dart';

void main() {
  test('email needs an @ and a dot after it', () {
    expect(validateEmail('ali@kbtu.kz'), null);
    expect(validateEmail('ali.kbtu.kz'), 'Email looks wrong');
    expect(validateEmail('ali@kbtu'), 'Email looks wrong');
    expect(validateEmail('@kbtu.kz'), 'Email looks wrong');
  });

  test('password needs eight characters', () {
    expect(validatePassword('12345678'), null);
    expect(validatePassword('1234567'), 'At least 8 characters');
  });
}
