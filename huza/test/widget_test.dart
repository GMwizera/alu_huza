import 'package:flutter_test/flutter_test.dart';

import 'package:huza/validators.dart';

void main() {
  group('Validators.email', () {
    test('accepts a well-formed email', () {
      expect(Validators.email('amina@alustudent.com'), isNull);
    });

    test('rejects missing @', () {
      expect(Validators.email('aminaalustudent.com'), isNotNull);
    });

    test('rejects empty', () {
      expect(Validators.email(''), 'Email is required');
    });
  });

  group('Validators.aluStudentEmail', () {
    test('accepts an ALU student email', () {
      expect(Validators.aluStudentEmail('amina@alustudent.com'), isNull);
    });

    test('rejects non-ALU email', () {
      expect(
        Validators.aluStudentEmail('amina@gmail.com'),
        contains('alustudent.com'),
      );
    });
  });

  group('Validators.password', () {
    test('accepts 8+ chars', () {
      expect(Validators.password('password1'), isNull);
    });

    test('rejects short', () {
      expect(Validators.password('short'), 'Minimum 8 characters');
    });
  });

  group('Validators.isAdmin', () {
    test('recognises admin email', () {
      expect(Validators.isAdmin('mamengisele@gmail.com'), isTrue);
    });

    test('does not misidentify other emails', () {
      expect(Validators.isAdmin('someone@gmail.com'), isFalse);
    });
  });
}
