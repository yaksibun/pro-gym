import 'package:flutter/material.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../check_in/presentation/widgets/decision_labels.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/repositories/plan_repository.dart';
import '../../../membership/domain/usecases/get_plans.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../../payments/presentation/widgets/payment_method_picker.dart';
import '../../domain/entities/member.dart';

/// Asks which subscription (monthly or VIP) is sold and how it is paid.
/// Prices follow the member's gender. Resolves to the choice, or null.
Future<({PlanType plan, PaymentMethod method})?> showSellSubscriptionDialog(BuildContext context, Member member) =>
    showDialog(context: context, builder: (_) => _SellSubscriptionDialog(member: member));

class _SellSubscriptionDialog extends StatefulWidget {
  const _SellSubscriptionDialog({required this.member});

  final Member member;

  @override
  State<_SellSubscriptionDialog> createState() => _SellSubscriptionDialogState();
}

class _SellSubscriptionDialogState extends State<_SellSubscriptionDialog> {
  PlanType _plan = PlanType.vip;
  PaymentMethod _method = PaymentMethod.cash;
  late final Future<List<Plan>> _plans = sl<GetPlans>()().then((r) => r.valueOrNull ?? const []);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.renewTitle),
      content: SizedBox(
        width: 400,
        child: FutureBuilder<List<Plan>>(
          future: _plans,
          builder: (context, snapshot) {
            final plans = snapshot.data ?? const <Plan>[];
            final offered = [
              for (final type in [PlanType.monthly, PlanType.vip])
                if (plans.ofType(type) != null) type,
            ];
            final price = plans.ofType(_plan)?.priceFor(widget.member.gender);
            String hint(Plan? p) => switch (p) {
                  null => '…',
                  Plan(type: PlanType.monthly, :final visitsPerPeriod) =>
                    l.planMonthlyHint(visitsPerPeriod ?? 0, context.money(p.priceFor(widget.member.gender))),
                  _ => l.planVipHint(p.durationDays ?? 30, context.money(p.priceFor(widget.member.gender))),
                };
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.member.fullName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                // A choice only when the gym sells more than one subscription.
                if (offered.length > 1) ...[
                  SegmentedButton<PlanType>(
                    showSelectedIcon: false,
                    segments: [for (final type in offered) ButtonSegment(value: type, label: Text(type.label(l)))],
                    selected: {_plan},
                    onSelectionChanged: (s) => setState(() => _plan = s.first),
                  ),
                  const SizedBox(height: 8),
                ] else
                  Text(_plan.label(l), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Text(hint(plans.ofType(_plan)), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(height: 16),
                PaymentMethodPicker(selected: _method, onChanged: (m) => setState(() => _method = m)),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(l.total, style: const TextStyle(color: AppColors.muted, fontSize: 15)),
                    const Spacer(),
                    Text(
                      price == null ? '…' : context.money(price),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 24),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((plan: _plan, method: _method)),
          child: Text(l.confirmRenew),
        ),
      ],
    );
  }
}
