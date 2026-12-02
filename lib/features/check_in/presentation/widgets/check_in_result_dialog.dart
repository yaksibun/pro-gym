import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/auth/permission_x.dart';
import '../../../auth/domain/entities/admin_user.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/time/date_x.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../payments/presentation/widgets/payment_method_picker.dart';
import '../../domain/entities/access_decision.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../domain/entities/check_in_outcome.dart';
import '../../domain/entities/visit.dart';
import '../cubit/check_in_result_cubit.dart';
import 'decision_labels.dart';

Future<void> showCheckInResultDialog(BuildContext context, CheckInOutcome outcome) {
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => sl<CheckInResultCubit>(param1: outcome),
      child: const CheckInResultDialog(),
    ),
  );
}

class CheckInResultDialog extends StatefulWidget {
  const CheckInResultDialog({super.key});

  @override
  State<CheckInResultDialog> createState() => _CheckInResultDialogState();
}

class _CheckInResultDialogState extends State<CheckInResultDialog> {
  static const _autoCloseAfter = Duration(seconds: 6);
  Timer? _autoClose;

  @override
  void initState() {
    super.initState();
    final outcome = context.read<CheckInResultCubit>().state.outcome;
    // A plain "faol" entry needs nothing from the admin: get out of the way.
    if (outcome.isRecorded && outcome.decision is SubscriptionActive) {
      _autoClose = Timer(_autoCloseAfter, () {
        if (mounted && !context.read<CheckInResultCubit>().state.touched) Navigator.of(context).pop();
      });
    }
  }

  @override
  void dispose() {
    _autoClose?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<CheckInResultCubit, CheckInResultState>(
      listenWhen: (previous, current) => previous.status != current.status || previous.touched != current.touched,
      listener: (context, state) {
        if (state.touched) _autoClose?.cancel();
        if (state.status == ResultStatus.cancelled) {
          final messenger = ScaffoldMessenger.of(context);
          Navigator.of(context).pop();
          messenger.showSnackBar(SnackBar(content: Text(l.entryCancelled)));
        }
      },
      builder: (context, state) {
        final header = _HeaderInfo.of(state.outcome, l);
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeaderBand(info: header),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _MemberRow(outcome: state.outcome),
                        const SizedBox(height: 16),
                        switch (state.mode) {
                          ResultMode.summary => _Summary(state: state),
                          ResultMode.renewing => _PaymentStep(
                              title: '${l.renewTitle} · ${state.salePlan.label(l)}',
                              price: _salePrice(state.outcome.decision, state.salePlan),
                              confirmLabel: l.confirmRenew,
                              onConfirm: context.read<CheckInResultCubit>().confirmSale,
                              showBack: true,
                            ),
                          ResultMode.payingDaily => _PaymentStep(
                              title: l.resultDaily,
                              price: _dailyPrice(state.outcome.decision),
                              confirmLabel: l.confirmDaily,
                              onConfirm: context.read<CheckInResultCubit>().confirmDailyPayment,
                              showBack: true,
                            ),
                        },
                        if (state.failure != null) ...[
                          const SizedBox(height: 12),
                          Text(l.errorGeneric, style: TextStyle(color: StatusTone.danger.fg, fontWeight: FontWeight.w600)),
                        ],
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

/// What the decision offers for [plan] at this member's price.
int _salePrice(AccessDecision d, PlanType plan) => switch (d) {
      SubscriptionExpiring(:final renewalPrice, plan: Plan(:final type)) when type == plan => renewalPrice,
      SubscriptionExpired(:final prices) ||
      VisitsUsedUp(:final prices) ||
      DayNotAllowed(:final prices) ||
      DailyPassRequired(:final prices) =>
        prices.of(plan),
      _ => 0,
    };

int _dailyPrice(AccessDecision d) => switch (d) {
      SubscriptionExpired(:final prices) ||
      VisitsUsedUp(:final prices) ||
      DayNotAllowed(:final prices) ||
      DailyPassRequired(:final prices) =>
        prices.daily,
      _ => 0,
    };

class _HeaderInfo {
  const _HeaderInfo(this.tone, this.icon, this.eyebrow, this.title);

  final StatusTone tone;
  final IconData icon;
  final String eyebrow;
  final String title;

  static _HeaderInfo of(CheckInOutcome o, AppLocalizations l) {
    final visit = o.visit;
    if (visit != null) {
      final recorded = l.titleEntryRecorded(Formatters.time(visit.at));
      if (visit.kind == VisitKind.trial) {
        return _HeaderInfo(StatusTone.success, Icons.card_giftcard_outlined, l.resultTrial, recorded);
      }
      return switch (o.decision) {
        SubscriptionActive(:final plan) =>
          _HeaderInfo(StatusTone.success, Icons.check_rounded, l.resultPlanActive(plan.type.label(l)), recorded),
        SubscriptionExpiring(:final plan, :final daysLeft, :final visitsLeft) => _HeaderInfo(
            StatusTone.warning,
            Icons.schedule_rounded,
            l.resultPlanExpiring(plan.type.label(l)),
            visitsLeft != null && visitsLeft <= daysLeft
                ? l.titleVisitsLeftRecorded(visitsLeft)
                : l.titleExpiringRecorded(daysLeft),
          ),
        DailyPassRequired() || SubscriptionExpired() || VisitsUsedUp() =>
          _HeaderInfo(StatusTone.success, Icons.check_rounded, l.resultDaily, recorded),
        AlreadyCheckedIn() || GymClosed() || DayNotAllowed() =>
          _HeaderInfo(StatusTone.success, Icons.check_rounded, l.resultAdmitted, recorded),
      };
    }
    return switch (o.decision) {
      SubscriptionActive(:final plan, :final daysLeft) =>
        _HeaderInfo(StatusTone.success, Icons.check_rounded, l.resultPlanActive(plan.type.label(l)), l.daysLeft(daysLeft)),
      SubscriptionExpiring(:final plan, :final daysLeft) => _HeaderInfo(
          StatusTone.warning, Icons.schedule_rounded, l.resultPlanExpiring(plan.type.label(l)), l.daysLeft(daysLeft)),
      SubscriptionExpired(:final plan) => _HeaderInfo(
          StatusTone.danger, Icons.close_rounded, l.resultPlanExpired(plan.type.label(l)), l.titleNotRecorded),
      VisitsUsedUp(:final limit) =>
        _HeaderInfo(StatusTone.warning, Icons.event_busy_outlined, l.resultVisitsUsedUp, l.titleVisitsUsedUp(limit)),
      DailyPassRequired(:final firstVisitFree) => firstVisitFree
          ? _HeaderInfo(StatusTone.info, Icons.card_giftcard_outlined, l.planTrial, l.planTrialHint)
          : _HeaderInfo(StatusTone.info, Icons.payments_outlined, l.resultDaily, l.titleTakePayment),
      AlreadyCheckedIn(:final firstVisitAt) => _HeaderInfo(
          StatusTone.neutral, Icons.repeat_rounded, l.resultAlreadyIn, l.titleAlreadyIn(Formatters.time(firstVisitAt))),
      GymClosed() => _HeaderInfo(StatusTone.neutral, Icons.lock_clock_outlined, l.resultClosed, l.titleClosed),
      DayNotAllowed() =>
        _HeaderInfo(StatusTone.warning, Icons.event_busy_outlined, l.resultDayNotAllowed, l.titleDayNotAllowed),
    };
  }
}

class _HeaderBand extends StatelessWidget {
  const _HeaderBand({required this.info});

  final _HeaderInfo info;

  @override
  Widget build(BuildContext context) {
    final tone = info.tone;
    return Container(
      color: tone.bg,
      padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: tone.fg, shape: BoxShape.circle),
            child: Icon(info.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.eyebrow.toUpperCase(),
                  style: TextStyle(color: tone.fg, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.7),
                ),
                const SizedBox(height: 2),
                Text(
                  info.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: tone.strong, fontSize: 19),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.close,
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close_rounded, color: tone.strong),
          ),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.outcome});

  final CheckInOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final member = outcome.member;
    return Row(
      children: [
        InitialsAvatar(initials: member.initials, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(member.fullName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                Formatters.phone(member.phone),
                style: const TextStyle(color: AppColors.muted, fontSize: 14, fontFeatures: [FontFeature.tabularFigures()]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.state});

  final CheckInResultState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final cubit = context.read<CheckInResultCubit>();
    final outcome = state.outcome;
    final decision = outcome.decision;
    final method = outcome.method.label(l);
    String day(DateTime d) => Formatters.dayMonth(d, lang);
    final busy = state.isWorking;
    final canSellVip = context.can(AdminPermission.vipSell);
    final canSellDaily = context.can(AdminPermission.dailyPass);
    void close() => Navigator.of(context).pop();

    final details = <Widget>[];
    Widget? note;
    Widget actions;

    // "Oylik sotish · 150 000" / "VIP uzaytirish · 300 000".
    Widget sellButton(PlanType plan, int price, {bool renew = false, bool primary = false}) {
      final label = renew
          ? l.actionRenewPlan(plan.label(l), context.money(price))
          : l.actionSellPlan(plan.label(l), context.money(price));
      final onPressed = busy ? null : () => cubit.startSale(plan);
      return primary
          ? FilledButton(onPressed: onPressed, child: Text(label))
          : OutlinedButton(onPressed: onPressed, child: Text(label));
    }

    Widget dailyButton(int price) => OutlinedButton(
          onPressed: busy ? null : cubit.startDailyPayment,
          child: Text(l.actionDailyToday(context.money(price))),
        );

    /// Renew / buy / pay today, as far as this admin may sell.
    Widget offers(List<Widget> sell, {Widget? daily, Widget? extra}) {
      final buttons = [
        if (canSellVip) ...sell,
        if (canSellDaily && daily != null) daily,
        ?extra,
      ];
      if (buttons.isEmpty) return _closeOnly(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final (i, b) in buttons.indexed) ...[if (i > 0) const SizedBox(height: 8), b]],
      );
    }

    switch (decision) {
      case SubscriptionActive(:final subscription, :final plan, :final daysLeft, :final coveredUntil, :final visitsLeft) ||
            SubscriptionExpiring(
              :final subscription,
              :final plan,
              :final daysLeft,
              :final coveredUntil,
              :final visitsLeft,
            ):
        final expiring = decision is SubscriptionExpiring;
        final limit = plan.visitsPerPeriod;
        final total = subscription.startDate.daysUntil(coveredUntil) + 1;
        details.addAll([
          _Detail(l.fieldPlan, plan.type.label(l)),
          _Detail(l.fieldPeriod, '${day(subscription.startDate)} – ${day(coveredUntil)}'),
          if (limit != null && visitsLeft != null)
            _Detail(
              l.fieldVisits,
              l.visitsProgress(limit - visitsLeft, limit, visitsLeft),
              emphasis: expiring && visitsLeft <= 2 ? StatusTone.warning : null,
            ),
          _Detail(l.fieldLeft, l.daysCount(daysLeft), emphasis: expiring && daysLeft <= 3 ? StatusTone.warning : null),
          _Detail(l.fieldMethod, method),
        ]);
        note = limit != null && visitsLeft != null
            ? _Progress(
                used: limit - visitsLeft,
                total: limit,
                tone: expiring ? StatusTone.warning : StatusTone.success,
                caption: expiring ? l.expiringHint : l.autoCloseHint,
              )
            : _Progress(
                used: total - daysLeft,
                total: total,
                tone: expiring ? StatusTone.warning : StatusTone.success,
                caption: '${l.daysUsed(total, total - daysLeft)} · ${expiring ? l.expiringHint : l.autoCloseHint}',
              );
        actions = decision is SubscriptionExpiring && outcome.isRecorded && canSellVip
            ? _ActionPair(
                primary: sellButton(plan.type, decision.renewalPrice, renew: true, primary: true),
                secondary: OutlinedButton(onPressed: close, child: Text(l.later)),
                tertiary: TextButton(onPressed: busy ? null : cubit.cancelEntry, child: Text(l.actionCancelEntry)),
              )
            : _closeAndCancel(context, busy);

      case SubscriptionExpired(:final endedOn, :final plan, :final prices):
        details.addAll([
          _Detail(l.fieldPlan, plan.type.label(l)),
          _Detail(l.fieldEnded, day(endedOn), emphasis: StatusTone.danger),
          _Detail(l.fieldMethod, method),
        ]);
        if (outcome.isRecorded) {
          actions = _closeAndCancel(context, busy);
        } else {
          note = Text(l.expiredChoose, style: const TextStyle(color: AppColors.muted, fontSize: 14));
          actions = offers(
            [
              sellButton(plan.type, prices.of(plan.type), renew: true, primary: true),
              for (final other in [PlanType.monthly, PlanType.vip])
                if (other != plan.type && prices.sells(other)) sellButton(other, prices.of(other)),
            ],
            daily: dailyButton(prices.daily),
          );
        }

      case VisitsUsedUp(:final plan, :final limit, :final coveredUntil, :final prices):
        details.addAll([
          _Detail(l.fieldPlan, plan.type.label(l)),
          _Detail(l.fieldVisits, l.visitsProgress(limit, limit, 0), emphasis: StatusTone.warning),
          _Detail(l.fieldMethod, method),
        ]);
        if (outcome.isRecorded) {
          actions = _closeAndCancel(context, busy);
        } else {
          note = _BodyText(l.visitsUsedUpBody(limit, day(coveredUntil)));
          actions = offers(
            [
              sellButton(plan.type, prices.of(plan.type), renew: true, primary: true),
              if (plan.type != PlanType.vip && prices.sells(PlanType.vip)) sellButton(PlanType.vip, prices.vip),
            ],
            daily: dailyButton(prices.daily),
          );
        }

      case DailyPassRequired(:final prices, :final firstVisitFree):
        details.addAll([
          _Detail(l.fieldPlan, firstVisitFree ? l.planTrial : l.planDaily),
          _Detail(l.fieldMethod, method),
        ]);
        if (outcome.isRecorded) {
          actions = _closeAndCancel(context, busy);
        } else {
          if (firstVisitFree) note = _BodyText(l.firstVisitFreeNote);
          actions = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (firstVisitFree && canSellDaily) ...[
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: StatusTone.success.fg,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: busy ? null : cubit.grantFreeVisit,
                  child: Text(l.actionFreeEntry),
                ),
                const SizedBox(height: 8),
                dailyButton(prices.daily),
              ] else if (canSellDaily)
                _PaymentStep(price: prices.daily, confirmLabel: l.confirmDaily, onConfirm: cubit.confirmDailyPayment),
              if (canSellVip)
                for (final plan in [PlanType.monthly, PlanType.vip])
                  if (prices.sells(plan)) ...[const SizedBox(height: 8), sellButton(plan, prices.of(plan))],
              if (!canSellVip && !canSellDaily) _closeOnly(context),
            ],
          );
        }

      case AlreadyCheckedIn(:final firstVisitAt, :final daysLeft, :final plan):
        details.addAll([
          _Detail(l.fieldPlan, plan == null ? l.planDaily : plan.type.label(l)),
          if (daysLeft != null) _Detail(l.fieldLeft, l.daysCount(daysLeft)),
          _Detail(l.fieldFirstVisit, Formatters.time(firstVisitAt)),
        ]);
        if (outcome.isRecorded) {
          actions = _closeAndCancel(context, busy);
        } else {
          note = _BodyText(l.alreadyInBody);
          actions = _closeAndOverride(context, busy);
        }

      case GymClosed(:final todayHours, :final hasSubscription):
        final hours = todayHours == null
            ? l.closedBodyDayOff
            : l.closedBodyHours('${Formatters.clock(todayHours.opens)}–${Formatters.clock(todayHours.closes)}');
        if (outcome.isRecorded) {
          actions = _closeAndCancel(context, busy);
        } else {
          note = _BodyText(hasSubscription ? '$hours ${l.closedVipHint}' : hours);
          actions = hasSubscription ? _closeAndOverride(context, busy) : _closeOnly(context);
        }

      case DayNotAllowed(:final plan, :final prices):
        details.add(_Detail(l.fieldPlan, plan.type.label(l)));
        if (outcome.isRecorded) {
          actions = _closeAndCancel(context, busy);
        } else {
          note = _BodyText(l.dayNotAllowedBody);
          actions = offers(
            [if (plan.type != PlanType.vip && prices.sells(PlanType.vip)) sellButton(PlanType.vip, prices.vip)],
            daily: dailyButton(prices.daily),
            extra: TextButton(onPressed: busy ? null : cubit.enterAnyway, child: Text(l.actionEnterAnyway)),
          );
        }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (details.isNotEmpty) ...[
          ...details,
          const SizedBox(height: 12),
        ],
        if (note != null) ...[
          note,
          const SizedBox(height: 16),
        ],
        actions,
      ],
    );
  }

  Widget _closeOnly(BuildContext context) => FilledButton(
        style: _darkButton,
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.close),
      );

  Widget _closeAndCancel(BuildContext context, bool busy) => _ActionPair(
        primary: _closeOnly(context),
        secondary: OutlinedButton(
          onPressed: busy ? null : context.read<CheckInResultCubit>().cancelEntry,
          child: Text(context.l10n.actionCancelEntry),
        ),
      );

  Widget _closeAndOverride(BuildContext context, bool busy) => _ActionPair(
        primary: _closeOnly(context),
        secondary: OutlinedButton(
          onPressed: busy ? null : context.read<CheckInResultCubit>().enterAnyway,
          child: Text(context.l10n.actionEnterAnyway),
        ),
      );
}

final _darkButton = FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.onDark);

class _ActionPair extends StatelessWidget {
  const _ActionPair({required this.primary, required this.secondary, this.tertiary});

  final Widget primary;
  final Widget secondary;
  final Widget? tertiary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: primary),
            const SizedBox(width: 10),
            Expanded(child: secondary),
          ],
        ),
        if (tertiary != null) ...[const SizedBox(height: 4), tertiary!],
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value, {this.emphasis});

  final String label;
  final String value;
  final StatusTone? emphasis;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 14)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: emphasis == null ? FontWeight.w600 : FontWeight.w700,
                color: emphasis?.fg ?? AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.used, required this.total, required this.tone, required this.caption});

  final int used;
  final int total;
  final StatusTone tone;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : used / total,
            minHeight: 8,
            backgroundColor: AppColors.lineSoft,
            color: tone.bar,
          ),
        ),
        const SizedBox(height: 6),
        Text(caption, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
      ],
    );
  }
}

class _BodyText extends StatelessWidget {
  const _BodyText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(color: AppColors.muted, fontSize: 14, height: 1.5));
}

/// Payment method, total and the confirm button.
class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    required this.price,
    required this.confirmLabel,
    required this.onConfirm,
    this.title,
    this.showBack = false,
  });

  final String? title;
  final int price;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<CheckInResultCubit>();
    final state = context.watch<CheckInResultCubit>().state;
    final busy = state.isWorking;
    final heading = title;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (heading != null) ...[
          Text(heading, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
        ],
        PaymentMethodPicker(
          selected: state.paymentMethod,
          onChanged: cubit.selectPaymentMethod,
          enabled: !busy,
        ),
        const SizedBox(height: 16),
        const Divider(height: 1),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(l.total, style: const TextStyle(color: AppColors.muted, fontSize: 15)),
            const Spacer(),
            Text(context.money(price), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 26)),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: busy ? null : onConfirm,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: busy
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(confirmLabel),
        ),
        if (showBack) ...[
          const SizedBox(height: 4),
          TextButton(onPressed: busy ? null : cubit.backToSummary, child: Text(l.back)),
        ],
      ],
    );
  }
}
