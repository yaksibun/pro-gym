import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/uz_phone_field.dart';
import '../../../payments/presentation/widgets/payment_method_picker.dart';
import '../../../members/presentation/widgets/gender_picker.dart';
import '../cubit/daily_pass_cubit.dart';

/// Walk-in visitor. Resolves to `true` when the entry was recorded.
Future<bool> showDailyPassDialog(BuildContext context) async {
  final recorded = await showDialog<bool>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => sl<DailyPassCubit>()..load(),
      child: const DailyPassDialog(),
    ),
  );
  return recorded ?? false;
}

class DailyPassDialog extends StatefulWidget {
  const DailyPassDialog({super.key});

  @override
  State<DailyPassDialog> createState() => _DailyPassDialogState();
}

class _DailyPassDialogState extends State<DailyPassDialog> {
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const tone = StatusTone.info;

    return BlocConsumer<DailyPassCubit, DailyPassState>(
      listenWhen: (p, c) => p.status != c.status && c.status == DailyPassStatus.done,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        final visit = state.sale?.visit;
        Navigator.of(context).pop(true);
        if (visit != null) {
          messenger.showSnackBar(SnackBar(content: Text(l.titleEntryRecorded(Formatters.time(visit.at)))));
        }
      },
      builder: (context, state) {
        final cubit = context.read<DailyPassCubit>();
        final busy = state.status != DailyPassStatus.idle;
        final failure = state.failure;
        final price = state.price;

        String? nameError;
        String? phoneError;
        if (failure case MemberExistsFailure(:final name, :final number)) {
          phoneError = l.validationMemberExists(name, number);
        }
        if (failure case ValidationFailure(:final reason)) {
          nameError = reason == ValidationReason.nameRequired ? l.validationNameRequired : null;
          phoneError = reason == ValidationReason.phoneInvalid ? l.validationPhoneInvalid : null;
        }

        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    color: tone.bg,
                    padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: tone.fg, shape: BoxShape.circle),
                          child: const Icon(Icons.payments_outlined, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.resultDaily.toUpperCase(),
                                style: TextStyle(color: tone.fg, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.7),
                              ),
                              Text(
                                l.titleTakePayment,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: tone.strong, fontSize: 19),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l.close,
                          onPressed: busy ? null : () => Navigator.of(context).pop(false),
                          icon: Icon(Icons.close_rounded, color: tone.strong),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Field(
                          label: '${l.fieldName} ${state.saveAsMember ? '' : l.optional}'.trim(),
                          child: TextField(
                            controller: _name,
                            enabled: !busy,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(errorText: nameError),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _Field(
                          label: '${l.fieldPhone} ${state.saveAsMember ? '' : l.optional}'.trim(),
                          child: UzPhoneField(controller: _phone, enabled: !busy, errorText: phoneError),
                        ),
                        const SizedBox(height: 14),
                        GenderPicker(selected: state.gender, onChanged: cubit.selectGender, enabled: !busy),
                        const SizedBox(height: 16),
                        PaymentMethodPicker(
                          selected: state.paymentMethod,
                          onChanged: cubit.selectPaymentMethod,
                          enabled: !busy,
                        ),
                        const SizedBox(height: 8),
                        CheckboxListTile(
                          value: state.saveAsMember,
                          onChanged: busy ? null : (v) => cubit.toggleSave(v ?? false),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(l.saveMember, style: const TextStyle(fontSize: 14)),
                        ),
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
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 26),
                            ),
                          ],
                        ),
                        if (failure != null && failure is! ValidationFailure && failure is! MemberExistsFailure) ...[
                          const SizedBox(height: 8),
                          Text(l.errorGeneric, style: TextStyle(color: StatusTone.danger.fg, fontWeight: FontWeight.w600)),
                        ],
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: busy || price == null
                              ? null
                              : () => cubit.submit(name: _name.text, phone: _phone.text),
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                          child: busy
                              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                              : Text(l.confirmDaily),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}
