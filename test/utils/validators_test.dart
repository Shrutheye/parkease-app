import 'package:flutter_test/flutter_test.dart';
import 'package:parkease_app/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email validator should reject invalid formats', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('invalid-email'), 'Please enter a valid email');
      expect(Validators.email('test@user.com'), isNull);
    });

    test('password validator should enforce complexity', () {
      expect(Validators.password(''), 'Password is required');
      expect(Validators.password('short'), 'Password must be at least 8 characters');
      expect(Validators.password('no_uppercase1!'), 'Password must contain at least one uppercase letter');
    });

    test('pincode validator should enforce 6 digits', () {
      expect(Validators.pincode('12345'), 'Pincode must be 6 digits');
      expect(Validators.pincode('1234567'), 'Pincode must be 6 digits');
      expect(Validators.pincode('abcdef'), 'Please enter a valid Indian pincode');
      expect(Validators.pincode('560001'), isNull);
    });
  });
}
