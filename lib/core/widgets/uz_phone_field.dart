import 'package:flutter/material.dart';

import '../format/uz_phone_input_formatter.dart';
import '../theme/app_colors.dart';

/// Uzbek mobile number field: a fixed "+998" in front, the admin types
/// only the 9 remaining digits.
class UzPhoneField extends StatelessWidget {
  const UzPhoneField({
    super.key,
    required this.controller,
    this.enabled = true,
    this.errorText,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final String? errorText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  static const _digitStyle = TextStyle(fontSize: 16, fontFeatures: [FontFeature.tabularFigures()]);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.phone,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: [UzPhoneInputFormatter()],
      style: _digitStyle.copyWith(fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: '90 123 45 67',
        errorText: errorText,
        // prefixIcon (not prefixText) so "+998" shows even when empty.
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 14, right: 6),
          child: Text('+998', style: _digitStyle.copyWith(color: AppColors.muted, fontWeight: FontWeight.w600)),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}
