import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/payment.dart';

/// Naqd · Karta · Click · Payme.
class PaymentMethodPicker extends StatelessWidget {
  const PaymentMethodPicker({super.key, required this.selected, required this.onChanged, this.enabled = true});

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String label(PaymentMethod m) => switch (m) {
          PaymentMethod.cash => l.payCash,
          PaymentMethod.card => l.payCard,
          PaymentMethod.click => l.payClick,
          PaymentMethod.payme => l.payPayme,
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.paymentMethod, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final (index, method) in PaymentMethod.values.indexed) ...[
              if (index > 0) const SizedBox(width: 6),
              Expanded(
                child: _MethodButton(
                  label: label(method),
                  selected: method == selected,
                  onTap: enabled ? () => onChanged(method) : null,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _MethodButton extends StatelessWidget {
  const _MethodButton({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.accentSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: selected ? AppColors.accent : AppColors.lineStrong, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? StatusTone.info.strong : AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
