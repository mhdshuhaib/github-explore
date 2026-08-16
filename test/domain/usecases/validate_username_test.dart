import 'package:flutter_test/flutter_test.dart';
import 'package:github_explorer/core/constants/app_strings.dart';
import 'package:github_explorer/domain/usecases/validate_username.dart';

void main() {
  const ValidateUsername validate = ValidateUsername();

  test('rejects empty and whitespace-only input', () {
    expect(validate(''), AppStrings.searchEmptyError);
    expect(validate('   '), AppStrings.searchEmptyError);
    expect(validate(null), AppStrings.searchEmptyError);
  });

  test('accepts valid handles, including edge shapes', () {
    for (final String handle in <String>[
      'octocat',
      'a',
      'torvalds',
      'user-name',
      'a-b-c',
      '123',
      'Flutter',
      'a' * 39,
    ]) {
      expect(validate.isValid(handle), isTrue, reason: 'should accept $handle');
    }
  });

  test('rejects handles GitHub itself would reject', () {
    for (final String handle in <String>[
      '-leading',
      'trailing-',
      'double--hyphen',
      'has space',
      'under_score',
      'dot.name',
      'a' * 40,
    ]) {
      expect(validate.isValid(handle), isFalse, reason: 'should reject $handle');
    }
  });

  test('trims surrounding whitespace before judging', () {
    expect(validate.isValid('  octocat  '), isTrue);
  });
}
