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
import '../../../../core/widgets/status_chip.dart';
import '../../../check_in/domain/entities/visit.dart';
import '../../../check_in/presentation/check_in_flow.dart';
import '../../../check_in/presentation/widgets/decision_labels.dart';
import '../../../membership/domain/entities/subscription.dart';
import '../../domain/entities/member.dart';
import '../../domain/entities/member_overview.dart';
import '../cubit/member_detail_cubit.dart';
import '../member_labels.dart';
import '../qr_share/share_qr_button.dart';
import 'edit_member_dialog.dart';
import 'member_qr_card.dart';
import 'sell_subscription_dialog.dart';

/// Everything about one member. [onChanged] runs after a sale, an edit or a
/// check-in, so the list can reload.
class MemberDetailPanel extends StatelessWidget {
  const MemberDetailPanel({
    super.key,
    required this.overview,
    required this.today,
    required this.onChanged,
  });

  final MemberOverview overview;
  final DateTime today;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(overview.member.id),
      create: (_) => sl<MemberDetailCubit>(param1: overview.member.id)..load(),
      child: BlocListener<MemberDetailCubit, MemberDetailState>(
        listenWhen: (p, c) =>
            c.updatedCount > p.updatedCount ||
            (c.soldUntil != null && p.soldUntil != c.soldUntil),
        listener: (context, state) {
          final until = state.soldUntil;
          if (until != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  context.l10n.vipSold(
                    Formatters.dayMonth(until, context.languageCode),
                  ),
                ),
              ),
            );
          }
          onChanged();
        },
        child: _DetailBody(overview: overview, today: today),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.overview, required this.today});

  final MemberOverview overview;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final member = overview.member;
    final cubit = context.read<MemberDetailCubit>();

    return BlocBuilder<MemberDetailCubit, MemberDetailState>(
      builder: (context, state) {
        final detail = state.detail;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                InitialsAvatar(initials: member.initials, size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.fullName,
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(fontSize: 20),
                      ),
                      Text(
                        [
                          if (member.number > 0) l.memberNumber(member.number),
                          Formatters.phone(member.phone),
                          switch (member.gender) {
                            Gender.male => l.genderMale,
                            Gender.female => l.genderFemale,
                            null => l.validationGenderRequired,
                          },
                        ].join(' · '),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.send_rounded,
                            size: 14,
                            color: overview.telegramLinked
                                ? StatusTone.info.fg
                                : AppColors.muted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            overview.telegramLinked
                                ? l.telegramLinked
                                : l.telegramNotLinked,
                            style: TextStyle(
                              fontSize: 12,
                              color: overview.telegramLinked
                                  ? StatusTone.info.fg
                                  : AppColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (context.can(AdminPermission.membersEdit))
                  IconButton(
                    tooltip: l.actionEdit,
                    onPressed: state.busy
                        ? null
                        : () => showEditMemberDialog(
                            context,
                            member,
                            (name, phone, gender) =>
                                cubit.update(fullName: name, phone: phone, gender: gender),
                          ),
                    icon: const Icon(Icons.edit_outlined),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.subtle,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  MemberQrCard(member: member, size: 150),
                  const SizedBox(height: 10),
                  ShareQrButton(member: member, expand: true),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _Subscription(
              overview: overview,
              today: today,
              subscriptions: detail?.subscriptions ?? const [],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (context.can(AdminPermission.vipSell))
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: state.busy
                          ? null
                          : () async {
                              final sale = await showSellSubscriptionDialog(context, member);
                              if (sale != null) await cubit.sellSubscription(sale.plan, sale.method);
                            },
                      icon: const Icon(Icons.workspace_premium_outlined),
                      label: Text(
                        overview.vipUntil == null
                            ? l.actionSellVip
                            : l.actionExtendVip,
                      ),
                    ),
                  ),
                const SizedBox(width: 10),
                if (context.can(AdminPermission.checkIn))
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: state.busy
                          ? null
                          : () async {
                              await checkInAndShowResult(context, member);
                              await cubit.visitsChanged();
                            },
                      icon: const Icon(Icons.login_rounded),
                      label: Text(l.actionCheckIn),
                    ),
                  ),
              ],
            ),
            if (state.failure != null) ...[
              const SizedBox(height: 8),
              Text(
                l.errorGeneric,
                style: TextStyle(
                  color: StatusTone.danger.fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 24),
            _SectionTitle(l.sectionVisits),
            if (detail == null)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (detail.visits.isEmpty)
              _Empty(l.noVisits)
            else
              for (final v in detail.visits)
                _Line(
                  left:
                      '${Formatters.dayMonth(v.at, lang)}, ${Formatters.time(v.at)}',
                  right:
                      '${v.kind.label(l)} · ${v.method.label(l)}${v.isRepeat ? ' · ${l.repeatEntry}' : ''}',
                  vip: v.kind == VisitKind.vip,
                ),
            const SizedBox(height: 20),
            _SectionTitle(l.sectionPayments),
            if (detail != null && detail.payments.isEmpty) _Empty(l.noPayments),
            if (detail != null)
              for (final p in detail.payments)
                _Line(
                  left:
                      '${Formatters.dayMonth(p.paidAt, lang)} · ${paymentPurposeLabel(l, p.purpose)}',
                  right:
                      '${context.money(p.amount)} · ${paymentMethodLabel(l, p.method)}',
                ),
          ],
        );
      },
    );
  }
}

class _Subscription extends StatelessWidget {
  const _Subscription({
    required this.overview,
    required this.today,
    required this.subscriptions,
  });

  final MemberOverview overview;
  final DateTime today;
  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final status = overview.statusOn(today);
    final chip = status.chip(l);
    final until = overview.vipUntil;

    // The period that is running now (or the last one), following renewals.
    final current =
        subscriptions.activeOn(today) ?? subscriptions.lastEndedBefore(today);
    final start = current?.startDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _SectionTitle(l.sectionSubscription)),
            StatusChip(label: chip.label, tone: chip.tone),
          ],
        ),
        if (until == null)
          Text(l.noVipYet, style: const TextStyle(color: AppColors.muted))
        else ...[
          _Line(left: l.fieldPlan, right: l.planVipMonth),
          if (start != null)
            _Line(
              left: l.fieldPeriod,
              right:
                  '${Formatters.dayMonth(start, lang)} – ${Formatters.dayMonth(until, lang)}',
            ),
          _Line(
            left: l.fieldLeft,
            right: status.kind == MemberStatusKind.vipExpired
                ? l.statusExpired
                : l.daysCount(status.daysLeft ?? 0),
          ),
          if (start != null && status.kind != MemberStatusKind.vipExpired) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value:
                    (start.daysUntil(today) + 1) / (start.daysUntil(until) + 1),
                minHeight: 8,
                backgroundColor: AppColors.lineSoft,
                color: chip.tone.bar,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text(text, style: const TextStyle(color: AppColors.muted)),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.left, required this.right, this.vip});

  final String left;
  final String right;
  final bool? vip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lineSoft)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              left,
              style: const TextStyle(
                fontSize: 14,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              right,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.muted,
                fontWeight: vip == true ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
