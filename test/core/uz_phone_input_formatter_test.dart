import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/format/uz_phone_input_formatter.dart';
import 'package:pro_gym/features/members/domain/value_objects/phone_number.dart';

TextEditingValue _value(String text, [int? cursor]) =>
    TextEditingValue(text: text, selection: TextSelection.collapsed(offset: cursor ?? text.length));

void main() {
  final formatter = UzPhoneInputFormatter();

  TextEditingValue type(String before, String after, [int? cursor]) =>
      formatter.formatEditUpdate(_value(before), _value(after, cursor));

  test('groups digits while typing', () {
    expect(type('', '9').text, '9');
    expect(type('90', '901').text, '90 1');
    expect(type('90 12', '90 123').text, '90 123');
    expect(type('90 123 4', '90 123 45').text, '90 123 45');
    expect(type('90 123 45 6', '90 123 45 67').text, '90 123 45 67');
  });

  test('stops at 9 digits', () {
    expect(type('90 123 45 67', '90 123 45 678').text, '90 123 45 67');
  });

  test('a pasted full number loses +998', () {
    final result = type('', '+998 (90) 123-45-67');
    expect(result.text, '90 123 45 67');
    expect(result.selection.baseOffset, result.text.length);
  });

  test('backspace on a space deletes the digit before it', () {
    // "90 1|" → user deletes the space between 0 and 1 (cursor after "90").
    final result = type('90 1', '901', 2);
    expect(result.text, '91');
    expect(result.selection.baseOffset, 1);
  });

  test('editing in the middle keeps the cursor next to the edited digit', () {
    // "90 123 45 67" → insert a digit is impossible (full); delete "2" at index 5.
    final result = type('90 123 45 67', '90 13 45 67', 4);
    expect(result.text, '90 134 56 7');
    expect(result.selection.baseOffset, 4);
  });

  test('the field value is accepted by the domain rule', () {
    expect(PhoneNumber.normalize('90 123 45 67'), '998901234567');
  });
}
