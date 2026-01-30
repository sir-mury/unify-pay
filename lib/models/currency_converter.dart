class CurrencyConversion {
  final String originalCurrency;
  final String newCurrency;
  final double conversionAmount;
  final double inputAmount;
  final DateTime timestamp;

  CurrencyConversion({
    required this.originalCurrency,
    required this.newCurrency,
    required this.inputAmount,
    required this.conversionAmount,
    required this.timestamp,
  });

  /// Factory constructor to parse a single item from the 'data' list.
  /// It dynamically finds the quote currency (e.g., USDC) and handles nulls.
  factory CurrencyConversion.fromJson(Map<String, dynamic> json) {
    // 1. Get Original Currency
    final String fromSymbol = json['symbol'] ?? 'Unknown';

    final double inputAmount = json['amount'];

    // 2. Parse the 'quote' map to find the New Currency and Price
    // The JSON structure is: "quote": { "USDC": { "price": ... } }
    final Map<String, dynamic> quoteMap = json['quote'] ?? {};

    // We assume the first key in 'quote' is the target currency (e.g., "USDC")
    String toSymbol = 'Unknown';
    double price = 0.0;
    DateTime time = DateTime.now();

    if (quoteMap.isNotEmpty) {
      toSymbol = quoteMap.keys.first; // e.g., "USDC"
      final targetData = quoteMap[toSymbol];

      // Handle the case where price might be null (as seen in your JSON)
      price = (targetData['price'] as num?)?.toDouble() ?? 0.0;

      // Use the specific quote timestamp if available, otherwise fallback to the item timestamp
      final timeString = targetData['last_updated'] ?? json['last_updated'];
      if (timeString != null) {
        time = DateTime.parse(timeString);
      }
    }

    return CurrencyConversion(
      originalCurrency: fromSymbol,
      inputAmount: inputAmount,
      newCurrency: toSymbol,
      conversionAmount: price,
      timestamp: time,
    );
  }

  @override
  String toString() {
    return '1 $originalCurrency = $conversionAmount $newCurrency (at $timestamp)';
  }
}
