import '../models/card_details.dart';
import '../models/bank_details.dart';

class CardParser {
  static CardDetails parseCard(String rawText) {
    String? cardNumber;
    String? expiryDate;
    String? holderName;

    // 1. Extract Card Number (13-19 digits, can have spaces or dashes)
    final cardRegex = RegExp(r'(\d{4}[ -]?\d{4,6}[ -]?\d{4,5}[ -]?\d{0,4})');
    final cardMatches = cardRegex.allMatches(rawText);

    for (var match in cardMatches) {
      String potentialNumber = match.group(0)!.replaceAll(RegExp(r'[\s-]'), '');
      if (potentialNumber.length >= 13 && potentialNumber.length <= 19 && isValidCard(potentialNumber)) {
        cardNumber = potentialNumber;
        break;
      }
    }

    // 2. Extract Expiry Date (MM/YY, MM-YY, MMYY)
    final expiryRegex = RegExp(r'(0[1-9]|1[0-2])[/-]?([2-9][0-9])');
    final expiryMatch = expiryRegex.firstMatch(rawText);
    if (expiryMatch != null) {
      expiryDate = "${expiryMatch.group(1)}/${expiryMatch.group(2)}";
    }

    // 3. Extract Holder Name (Heuristic: Lines that look like names, avoiding numbers and common card labels)
    List<String> lines = rawText.split('\n');
    final commonLabels = ['VISA', 'MASTERCARD', 'DEBIT', 'CREDIT', 'EXPIRES', 'VALID', 'THRU', 'CARD HOLDER'];
    
    for (var line in lines) {
      String cleanLine = line.trim().toUpperCase();
      if (cleanLine.isEmpty) continue;
      
      // Avoid lines with numbers
      if (cleanLine.contains(RegExp(r'\d'))) continue;
      
      // Avoid common labels
      bool isLabel = false;
      for (var label in commonLabels) {
        if (cleanLine.contains(label)) {
          isLabel = true;
          break;
        }
      }
      if (isLabel) continue;

      // Simplistic name detection: length check and multiple words
      if (cleanLine.length > 3 && cleanLine.split(' ').length >= 2) {
        holderName = cleanLine;
        // Usually, the name is not the first thing, but let's take the first viable one after some filtering
        break; 
      }
    }

    return CardDetails(
      cardNumber: cardNumber,
      expiryDate: expiryDate,
      holderName: holderName,
      isValid: cardNumber != null,
    );
  }

  static bool isValidCard(String cardNumber) {
    if (cardNumber.isEmpty) return false;
    
    int sum = 0;
    bool alternate = false;
    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int n = int.parse(cardNumber[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) {
          n -= 9;
        }
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }
}

class PassbookParser {
  static BankDetails parsePassbook(String rawText) {
    String? accountHolderName;
    String? accountNumber;
    String? ifscCode;

    // 1. Extract IFSC Code (4 chars, 0, 6 digits/chars)
    final ifscRegex = RegExp(r'[A-Z]{4}0[A-Z0-9]{6}');
    final ifscMatch = ifscRegex.firstMatch(rawText.toUpperCase());
    if (ifscMatch != null) {
      ifscCode = ifscMatch.group(0);
    }

    // 2. Extract Account Number
    // Heuristic: Often 9-18 digits. Avoid IFSC and dates.
    final accRegex = RegExp(r'\b\d{9,18}\b');
    final accMatches = accRegex.allMatches(rawText);
    for (var match in accMatches) {
      String potential = match.group(0)!;
      // If we have multiple, the one near keywords like "A/C" or "Account" might be better
      // For now, let's take the first one that isn't just a date or something
      accountNumber = potential;
      break; 
    }

    // 3. Extract Name
    // Usually near "Name" or "Account Holder"
    List<String> lines = rawText.split('\n');
    for (int i = 0; i < lines.length; i++) {
      String line = lines[i].toUpperCase();
      if (line.contains('NAME') || line.contains('HOLDER')) {
        // Look in the same line or next line
        String namePart = line.replaceAll(RegExp(r'.*(NAME|HOLDER)[:\s]*'), '').trim();
        if (namePart.length > 3) {
          accountHolderName = namePart;
        } else if (i + 1 < lines.length) {
          accountHolderName = lines[i+1].trim();
        }
        break;
      }
    }

    return BankDetails(
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      ifscCode: ifscCode,
    );
  }
}
