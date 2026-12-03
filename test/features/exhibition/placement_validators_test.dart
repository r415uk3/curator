import 'package:curator/features/exhibition/placement_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the place must be a whole number from 1 to 20', () {
    expect(validatePosition('2'), null);
    expect(validatePosition(' 20 '), null);
    expect(validatePosition('0'), 'From 1 to 20');
    expect(validatePosition('21'), 'From 1 to 20');
    expect(validatePosition('two'), 'Enter a number');
    expect(validatePosition(''), 'Enter a number');
  });

  test('the work needs a title', () {
    expect(validateTitle('Wave'), null);
    expect(validateTitle(' a '), 'Name the work');
    expect(validateTitle(null), 'Name the work');
  });
}
