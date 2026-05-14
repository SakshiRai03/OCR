class CardDetails {
  final String? cardNumber;
  final String? expiryDate;
  final String? holderName;
  final bool isValid;

  CardDetails({
    this.cardNumber,
    this.expiryDate,
    this.holderName,
    this.isValid = false,
  });

  String get maskedCardNumber {
    if (cardNumber == null || cardNumber!.length < 4) return 'XXXX XXXX XXXX XXXX';
    final lastFour = cardNumber!.substring(cardNumber!.length - 4);
    return 'XXXX XXXX XXXX $lastFour';
  }
}
