import 'package:flutter_test/flutter_test.dart';
import 'package:oku_parking_app/utils/validators.dart';

void main() {
  group('isValidEmail', () {
    test('accepts a standard email address', () {
      expect(isValidEmail('hazim@example.com'), isTrue);
    });

    test('rejects addresses without a domain suffix', () {
      expect(isValidEmail('hazim@example'), isFalse);
      expect(isValidEmail('hazim.example.com'), isFalse);
    });
  });

  group('isValidOkuId', () {
    test('accepts two letters followed by twelve digits', () {
      expect(isValidOkuId('LD110112000833'), isTrue);
      expect(isValidOkuId('ld110112000833'), isTrue);
    });

    test('rejects IDs with the wrong letter or digit count', () {
      expect(isValidOkuId('L110112000833'), isFalse);
      expect(isValidOkuId('LDD10112000833'), isFalse);
      expect(isValidOkuId('LD11011200083'), isFalse);
    });
  });
}
