import 'package:flutter/services.dart';

/// Phone input after a fixed "+998" prefix: keeps 9 digits and groups them
/// as "90 123 45 67" while typing. A pasted full number ("+998 90 ...")
/// loses its country code.
class UzPhoneInputFormatter extends TextInputFormatter {
  static const maxDigits = 9;
  static final _nonDigit = RegExp(r'\D');

  /// "901234567" → "90 123 45 67".
  static String format(String digits) {
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 5 || i == 7) out.write(' ');
      out.write(digits[i]);
    }
    return out.toString();
  }

  static String _digitsOf(String text) {
    var digits = text.replaceAll(_nonDigit, '');
    if (digits.length > maxDigits && digits.startsWith('998')) digits = digits.substring(3);
    return digits.length > maxDigits ? digits.substring(0, maxDigits) : digits;
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final cursor = newValue.selection.end.clamp(0, newValue.text.length);
    final rawDigits = newValue.text.replaceAll(_nonDigit, '');
    var digits = _digitsOf(newValue.text);
    var digitsBeforeCursor = newValue.text.substring(0, cursor).replaceAll(_nonDigit, '').length;

    // Backspace on a separator: delete the digit in front of it instead,
    // otherwise the space would just reappear and nothing would change.
    final deletedOnlySeparator = newValue.text.length < oldValue.text.length &&
        rawDigits == oldValue.text.replaceAll(_nonDigit, '');
    if (deletedOnlySeparator && digitsBeforeCursor > 0) {
      digits = digits.substring(0, digitsBeforeCursor - 1) + digits.substring(digitsBeforeCursor);
      digitsBeforeCursor--;
    }

    // Country code dropped or extra digits cut: put the cursor at the end.
    if (rawDigits.length != digits.length && !deletedOnlySeparator) digitsBeforeCursor = digits.length;
    digitsBeforeCursor = digitsBeforeCursor.clamp(0, digits.length);

    final formatted = format(digits);
    var offset = 0;
    for (var seen = 0; offset < formatted.length && seen < digitsBeforeCursor; offset++) {
      if (formatted[offset] != ' ') seen++;
    }
    return TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: offset));
  }
}
