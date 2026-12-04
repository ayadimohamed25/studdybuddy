import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/features/auth/domain/validation/auth_validators.dart';

void main() {
  group('normalizeEmail', () {
    test('trims spaces and lowercases', () {
      expect(AuthValidators.normalizeEmail('  Ana@Mail.COM '), 'ana@mail.com');
    });
  });

  group('name', () {
    test('accepts 2 to 40 characters', () {
      expect(AuthValidators.name('Al'), isNull);
      expect(AuthValidators.name('a' * 40), isNull);
    });

    test('rejects fewer than 2 characters after trimming', () {
      expect(AuthValidators.name(' A '), isNotNull);
    });

    test('rejects more than 40 characters', () {
      expect(AuthValidators.name('a' * 41), isNotNull);
    });
  });

  group('email', () {
    test('accepts a valid email with spaces and uppercase', () {
      expect(AuthValidators.email(' Ana@Mail.com '), isNull);
    });

    test('rejects an empty email', () {
      expect(AuthValidators.email('  '), 'Email is required');
    });

    test('rejects an email without @ or domain', () {
      expect(AuthValidators.email('ana.mail.com'), 'Enter a valid email');
      expect(AuthValidators.email('ana@mail'), 'Enter a valid email');
    });
  });

  group('password', () {
    test('accepts 8 or more characters', () {
      expect(AuthValidators.password('12345678'), isNull);
    });

    test('rejects fewer than 8 characters', () {
      expect(AuthValidators.password('1234567'), isNotNull);
    });
  });

  group('requiredPassword', () {
    test('rejects an empty password', () {
      expect(AuthValidators.requiredPassword(''), 'Password is required');
    });

    test('accepts any non-empty password', () {
      expect(AuthValidators.requiredPassword('x'), isNull);
    });
  });

  group('confirmPassword', () {
    test('accepts a matching confirmation', () {
      expect(AuthValidators.confirmPassword('secret12', 'secret12'), isNull);
    });

    test('rejects a different confirmation', () {
      expect(
        AuthValidators.confirmPassword('secret12', 'secret13'),
        'Passwords do not match',
      );
    });
  });
}
