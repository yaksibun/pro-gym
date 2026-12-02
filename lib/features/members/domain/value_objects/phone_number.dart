/// Uzbek mobile numbers, stored as 12 digits: "998901234567".
abstract final class PhoneNumber {
  /// Accepts "+998 90 123 45 67", "901234567", "998901234567"...
  /// Returns `null` when the input is not a valid Uzbek number.
  static String? normalize(String? input) {
    if (input == null) return null;
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 9) return '998$digits';
    if (digits.length == 12 && digits.startsWith('998')) return digits;
    return null;
  }
}
