import 'package:flutter_test/flutter_test.dart';
import 'package:demo_project/utils/parsers.dart';

void main() {
  group('CardParser Tests', () {
    test('isValidCard should return true for valid Luhn numbers', () {
      expect(CardParser.isValidCard('79927398713'), true);
      expect(CardParser.isValidCard('4532015112830360'), true);
    });

    test('isValidCard should return false for invalid Luhn numbers', () {
      expect(CardParser.isValidCard('79927398710'), false);
    });

    test('parseCard should extract details from raw text', () {
      const rawText = '''
        VISA DEBIT
        4532 0151 1283 0360
        VALID THRU 12/25
        JOHN DOE
      ''';
      final details = CardParser.parseCard(rawText);
      expect(details.cardNumber, '4532015112830360');
      expect(details.expiryDate, '12/25');
      expect(details.holderName, 'JOHN DOE');
      expect(details.isValid, true);
    });
  });

  group('PassbookParser Tests', () {
    test('parsePassbook should extract details from raw text', () {
      const rawText = '''
        STATE BANK OF INDIA
        Account Holder: JANE SMITH
        A/C No: 123456789012
        IFSC: SBIN0001234
        Branch: Mumbai
      ''';
      final details = PassbookParser.parsePassbook(rawText);
      expect(details.accountHolderName, 'JANE SMITH');
      expect(details.accountNumber, '123456789012');
      expect(details.ifscCode, 'SBIN0001234');
    });
  });
}
