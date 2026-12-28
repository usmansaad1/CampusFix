import 'package:flutter_test/flutter_test.dart';
import 'package:campusfix/utils/helpers.dart';
import 'package:campusfix/utils/validators.dart';

void main() {
  group('Email validation', () {
    test('empty email shows an error', () {
      expect(Validators.email(''), 'Email is required');
    });

    test('only university emails are accepted on sign up', () {
      expect(Validators.universityEmail('ali@gmail.com'), isNotNull);
      expect(Validators.universityEmail('bcs233034@cust.pk'), isNull);
    });
  });

  group('Password validation', () {
    test('short password is rejected', () {
      expect(Validators.newPassword('abc1'), isNotNull);
    });

    test('password needs letters and numbers', () {
      expect(Validators.newPassword('abcdefgh'), isNotNull);
      expect(Validators.newPassword('campus2026'), isNull);
    });
  });

  group('Role detection', () {
    test('registration number email is a student', () {
      expect(Helpers.detectRole('bcs233034@cust.pk'), 'student');
    });

    test('other university email is a teacher', () {
      expect(Helpers.detectRole('usman.ali@cust.pk'), 'teacher');
    });
  });
}