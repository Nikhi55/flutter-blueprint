import 'package:flutter_test/flutter_test.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('returns null for valid email', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('a.b+c@sub.example.co.uk'), isNull);
    });

    test('returns error for empty or null', () {
      expect(Validators.email(null), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('returns error for malformed email', () {
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('@example.com'), isNotNull);
      expect(Validators.email('user@'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('returns null for password >= 8 chars', () {
      expect(Validators.password('12345678'), isNull);
      expect(Validators.password('aVeryLongPassword123'), isNull);
    });

    test('returns error for empty', () {
      expect(Validators.password(null), isNotNull);
      expect(Validators.password(''), isNotNull);
    });

    test('returns error for password < 8 chars', () {
      expect(Validators.password('1234567'), isNotNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('returns null when passwords match', () {
      expect(Validators.confirmPassword('hunter22', 'hunter22'), isNull);
    });

    test('returns error when passwords differ', () {
      expect(Validators.confirmPassword('hunter22', 'hunter23'), isNotNull);
    });

    test('returns error when confirm is empty', () {
      expect(Validators.confirmPassword('', 'hunter22'), isNotNull);
      expect(Validators.confirmPassword(null, 'hunter22'), isNotNull);
    });
  });

  group('Validators.name', () {
    test('returns null for valid name', () {
      expect(Validators.name('Ada Lovelace'), isNull);
      expect(Validators.name('Al'), isNull);
    });

    test('returns error for empty or single char', () {
      expect(Validators.name(null), isNotNull);
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('A'), isNotNull);
    });
  });
}
