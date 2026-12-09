import 'package:flutter_test/flutter_test.dart';
import 'package:warmup3_form/main.dart';

void main() {
  group('Name validation', () {
    test('returns error for empty name', () {
      expect(validateName(''), 'Name is required');
    });

    test('returns error for short name', () {
      expect(
        validateName('A'),
        'Name must contain at least 2 characters',
      );
    });

    test('accepts valid name', () {
      expect(validateName('Aiganym'), null);
    });
  });

  group('Email validation', () {
    test('returns error for empty email', () {
      expect(validateEmail(''), 'Email is required');
    });

    test('returns error for invalid email', () {
      expect(validateEmail('example'), 'Enter a valid email');
    });

    test('accepts valid email', () {
      expect(validateEmail('test@example.com'), null);
    });
  });
}