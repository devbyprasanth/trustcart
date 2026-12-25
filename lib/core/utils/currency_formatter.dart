/// Formats numeric prices into Indian Rupee (`₹`) display strings.
String formatInr(double amount) {
  final isWhole = amount == amount.roundToDouble();
  final raw = isWhole ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);
  final parts = raw.split('.');
  final intPart = parts[0];

  // Indian numbering system grouping (e.g., 1,00,000)
  final formattedInt = _groupIndianDigits(intPart);
  if (parts.length == 2) {
    return '₹$formattedInt.${parts[1]}';
  }
  return '₹$formattedInt';
}

String _groupIndianDigits(String digits) {
  if (digits.length <= 3) return digits;
  final lastThree = digits.substring(digits.length - 3);
  final rest = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();
  for (var i = 0; i < rest.length; i++) {
    if (i > 0 && (rest.length - i) % 2 == 0) {
      buffer.write(',');
    }
    buffer.write(rest[i]);
  }
  return '${buffer.toString()},$lastThree';
}
