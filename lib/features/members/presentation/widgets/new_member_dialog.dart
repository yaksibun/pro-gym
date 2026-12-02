import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/uz_phone_field.dart';
import '../../../payments/presentation/widgets/payment_method_picker.dart';
import '../../domain/entities/member.dart';
import '../cubit/new_member_cubit.dart';
import '../qr_share/publish_member_card.dart';
import '../qr_share/share_qr_button.dart';
import 'gender_picker.dart';
import 'member_qr_card.dart';

/// Resolves to the new member when the admin taps "Hozir kiritish".
///
/// With [admit] (opened at the door) the member enters right away: the free
/// first visit or today's paid visit is recorded by the dialog itself.
Future<Member?> showNewMemberDialog(BuildContext context, {bool admit = false}) {
  return showDialog<Member>(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider(
      create: (_) => sl<NewMemberCubit>(param1: admit)..load(),
      child: const NewMemberDialog(),
    ),
  );
}

class NewMemberDialog extends StatefulWidget {
  const NewMemberDialog({super.key});

  @override
  State<NewMemberDialog> createState() => _NewMemberDialogState();
}

class _NewMemberDialogState extends State<NewMemberDialog> {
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
    return BlocConsumer<NewMemberCubit, NewMemberState>(
      listenWhen: (p, c) => p.member == null && c.member != null,
      // Store the card for the Telegram bot as soon as the member exists.
      listener: (_, state) => unawaited(publishMemberCard(state.member!)),
      builder: (context, state) {
        final saved = state.status == NewMemberStatus.saved && state.member != null;
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              child: saved ? _Saved(state: state) : _Form(name: _name, phone: _phone, state: state),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.tone, required this.icon, required this.title, this.onClose});

  final StatusTone tone;
  final IconData icon;
  final String title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tone.bg,
      padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: tone.fg, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: tone.strong, fontSize: 19)),
          ),
          IconButton(
            tooltip: context.l10n.close,
            onPressed: onClose,
            icon: Icon(Icons.close_rounded, color: tone.strong),
          ),
        ],
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.name, required this.phone, required this.state});

  final TextEditingController name;
  final TextEditingController phone;
  final NewMemberState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<NewMemberCubit>();
    final busy = state.status == NewMemberStatus.saving;
    final total = state.priceOf(state.choice);

    String? nameError;
    String? phoneError;
    String? genderError;
    final failure = state.failure;
    if (failure case MemberExistsFailure(:final name, :final number)) {
      phoneError = l.validationMemberExists(name, number);
    }
    if (failure case ValidationFailure(:final reason)) {
      nameError = reason == ValidationReason.nameRequired ? l.validationNameRequired : null;
      phoneError = reason == ValidationReason.phoneInvalid ? l.validationPhoneInvalid : null;
      genderError = reason == ValidationReason.genderRequired ? l.validationGenderRequired : null;
    }

    String title(NewMemberChoice c) => switch (c) {
          NewMemberChoice.trial => l.planTrial,
          NewMemberChoice.daily => l.planDaily,
          NewMemberChoice.monthly => l.planMonthly,
          NewMemberChoice.vip => l.kindVip,
        };
    String subtitle(NewMemberChoice c) => switch (c) {
          NewMemberChoice.trial => l.planTrialHint,
          NewMemberChoice.daily => state.admit ? l.planDailyTitle : l.planNone,
          NewMemberChoice.monthly => l.planMonthlyTitle,
          NewMemberChoice.vip => l.planVipTitle,
        };
    String money(int? p) => p == null ? '…' : (p == 0 ? l.free : context.money(p));

    final cta = switch (state.choice) {
      NewMemberChoice.trial => l.actionFreeEntry,
      NewMemberChoice.daily => state.admit ? l.payAndEnter : l.memberSave,
      _ => l.memberSaveAndPay,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          tone: StatusTone.info,
          icon: Icons.person_add_alt_1_outlined,
          title: l.newMemberTitle,
          onClose: busy ? null : () => Navigator.of(context).pop(),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Label(l.fieldName),
              TextField(
                controller: name,
                enabled: !busy,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(errorText: nameError),
              ),
              const SizedBox(height: 14),
              _Label(l.fieldPhone),
              UzPhoneField(controller: phone, enabled: !busy, errorText: phoneError),
              const SizedBox(height: 14),
              _Label(l.genderLabel),
              GenderPicker(selected: state.gender, onChanged: cubit.selectGender, enabled: !busy),
              if (genderError != null) ...[
                const SizedBox(height: 6),
                Text(genderError, style: TextStyle(color: StatusTone.danger.fg, fontSize: 13)),
              ],
              const SizedBox(height: 14),
              _Label(l.fieldPlan),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 10) / 2;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final c in state.choices)
                        SizedBox(
                          width: width,
                          child: _PlanOption(
                            title: title(c),
                            subtitle: subtitle(c),
                            price: money(state.priceOf(c)),
                            selected: state.choice == c,
                            onTap: busy ? null : () => cubit.select(c),
                          ),
                        ),
                    ],
                  );
                },
              ),
              if (state.takesPayment) ...[
                const SizedBox(height: 16),
                PaymentMethodPicker(
                  selected: state.paymentMethod,
                  onChanged: cubit.selectPaymentMethod,
                  enabled: !busy,
                ),
              ],
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(l.total, style: const TextStyle(color: AppColors.muted, fontSize: 15)),
                  const Spacer(),
                  Text(money(total), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 26)),
                ],
              ),
              if (failure != null && failure is! ValidationFailure && failure is! MemberExistsFailure) ...[
                const SizedBox(height: 12),
                Text(l.errorGeneric, style: TextStyle(color: StatusTone.danger.fg, fontWeight: FontWeight.w600)),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: busy || state.plans.isEmpty ? null : () => cubit.submit(name: name.text, phone: phone.text),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: state.choice == NewMemberChoice.trial ? StatusTone.success.fg : null,
                ),
                child: busy
                    ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(cta),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Saved extends StatelessWidget {
  const _Saved({required this.state});

  final NewMemberState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final member = state.member!;
    final visit = state.visit;
    final failure = state.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          tone: StatusTone.success,
          icon: Icons.check_rounded,
          title: visit == null ? l.memberAdded : l.titleEntryRecorded(Formatters.time(visit.at)),
          onClose: () => Navigator.of(context).pop(),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MemberQrCard(member: member, size: 200),
              const SizedBox(height: 12),
              const MemberQrHint(),
              if (failure != null) ...[
                const SizedBox(height: 12),
                Text(
                  failure is ValidationFailure && failure.reason == ValidationReason.firstVisitUsed
                      ? l.errorFirstVisitUsed
                      : l.errorGeneric,
                  style: TextStyle(color: StatusTone.danger.fg, fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 16),
              ShareQrButton(member: member, expand: true),
              const SizedBox(height: 10),
              if (visit == null)
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(member),
                        child: Text(l.actionCheckInNow),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.close)),
                    ),
                  ],
                )
              else
                FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.close)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
      );
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String price;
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
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? AppColors.accent : AppColors.lineStrong, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subtitle, maxLines: 2, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
