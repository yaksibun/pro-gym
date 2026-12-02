import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di/injection.dart';
import '../../../app/router/app_routes.dart';
import '../../../core/format/formatters.dart';
import '../../../core/l10n/l10n_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_chip.dart';
import '../../check_in/domain/entities/visit.dart';
import '../../check_in/presentation/widgets/decision_labels.dart';
import '../../members/presentation/member_labels.dart';
import '../domain/get_dashboard.dart';
import 'dashboard_cubit.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DashboardCubit>()..load(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<DashboardCubit>();
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final data = state.data;
        if (data == null) {
          return state.loading
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l.errorGeneric),
                      const SizedBox(height: 12),
                      OutlinedButton(onPressed: cubit.load, child: Text(l.retry)),
                    ],
                  ),
                );
        }

        return RefreshIndicator(
          onRefresh: cubit.load,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              Widget pair(Widget a, Widget b, {int flexA = 2}) => wide
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [Expanded(flex: flexA, child: a), const SizedBox(width: 16), Expanded(child: b)],
                      ),
                    )
                  : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [a, const SizedBox(height: 16), b]);

              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              Formatters.weekdayDayMonth(data.today, context.languageCode),
                              style: const TextStyle(color: AppColors.muted),
                            ),
                            Text(l.dashboardTitle, style: Theme.of(context).textTheme.headlineMedium),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l.refresh,
                        onPressed: state.loading ? null : cubit.load,
                        icon: state.loading
                            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _Kpis(data: data),
                  const SizedBox(height: 16),
                  pair(_WeekChart(week: data.week), _Expiring(data: data)),
                  const SizedBox(height: 16),
                  pair(_RecentVisits(visits: data.visitsToday), _PaymentsToday(data: data)),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tiles = [
      _Kpi(label: l.kpiVisitsToday, value: '${data.visitsTotal}', note: l.kpiVisitsBreakdown(data.visitsVip, data.visitsDaily)),
      _Kpi(label: l.kpiActiveVip, value: '${data.activeVip}', note: l.kpiMembersTotal(data.members.length)),
      _Kpi(
        label: l.kpiExpiring,
        value: '${data.expiring.length}',
        note: l.kpiExpiringHint,
        warn: data.expiring.isNotEmpty,
      ),
      _Kpi(
        label: l.kpiRevenueToday,
        value: Formatters.money(data.revenueToday),
        note: '${l.money('').trim()} · ${l.kpiRevenueBreakdown(Formatters.money(data.revenueDaily), Formatters.money(data.revenueVip))}',
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900 ? 4 : 2;
        final width = (constraints.maxWidth - 16 * (columns - 1)) / columns;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [for (final t in tiles) SizedBox(width: width, child: t)],
        );
      },
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.label, required this.value, required this.note, this.warn = false});

  final String label;
  final String value;
  final String note;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 14))),
                if (warn) Icon(Icons.schedule_rounded, size: 18, color: StatusTone.warning.fg),
              ],
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 34,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ),
            const SizedBox(height: 2),
            Text(note, maxLines: 2, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18))),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// One bar per day; today is lighter because it is not over yet.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.week});

  final List<DayVisits> week;

  static const _chartHeight = 180.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final peak = week.map((d) => d.count).fold(0, math.max);
    // Round the axis up to a tidy number so the gridline labels are real values.
    final step = peak <= 10 ? 5 : (peak <= 40 ? 10 : 20);
    final axisMax = math.max(step, ((peak + step - 1) ~/ step) * step);
    final ticks = [for (var v = 0; v <= axisMax; v += step) v];

    return _Section(
      title: l.chartTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: [for (final d in week) '${Formatters.dayMonth(d.day, lang)}: ${d.closed && d.count == 0 ? l.chartClosed : d.count}'].join(', '),
            excludeSemantics: true,
            child: SizedBox(
              height: _chartHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 28,
                    child: Stack(
                      children: [
                        for (final t in ticks)
                          Positioned(
                            right: 4,
                            bottom: (t / axisMax) * (_chartHeight - 8) - 6,
                            child: Text('$t', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        for (final t in ticks)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: (t / axisMax) * (_chartHeight - 8),
                            child: Container(height: 1, color: t == 0 ? AppColors.lineStrong : AppColors.lineSoft),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final (i, d) in week.indexed)
                              Expanded(
                                child: Tooltip(
                                  message: '${Formatters.dayMonth(d.day, lang)}: ${d.count}',
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (d.count == peak && peak > 0 || i == week.length - 1)
                                        Text('${d.count}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                      if (d.closed && d.count == 0)
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 6),
                                          child: Text(l.chartClosed, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                                        ),
                                      Container(
                                        width: 26,
                                        height: d.count == 0 ? 0 : math.max(2, (d.count / axisMax) * (_chartHeight - 8) - 16),
                                        decoration: BoxDecoration(
                                          color: i == week.length - 1 ? const Color(0xFF9DB1FF) : AppColors.accent,
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const SizedBox(width: 28),
              for (final (i, d) in week.indexed)
                Expanded(
                  child: Text(
                    '${Formatters.weekday(d.day.weekday, lang, short: true)} ${d.day.day}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: i == week.length - 1 ? AppColors.ink : AppColors.muted,
                      fontWeight: i == week.length - 1 ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(l.chartTodayPartial, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Expiring extends StatelessWidget {
  const _Expiring({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final expiring = data.expiring;
    return _Section(
      title: l.expiringTitle,
      trailing: expiring.isEmpty ? null : StatusChip(label: '${expiring.length}', tone: StatusTone.warning),
      child: expiring.isEmpty
          ? Text(l.expiringEmpty, style: const TextStyle(color: AppColors.muted))
          : Column(
              children: [
                for (final m in expiring.take(6))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(m.member.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(Formatters.dayMonth(m.vipUntil!, lang)),
                    trailing: StatusChip(label: m.statusOn(data.today).chip(l).label, tone: StatusTone.warning),
                    onTap: () => context.go(AppRoutes.members),
                  ),
              ],
            ),
    );
  }
}

class _RecentVisits extends StatelessWidget {
  const _RecentVisits({required this.visits});

  final List<Visit> visits;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _Section(
      title: l.todayTitle,
      child: visits.isEmpty
          ? Text(l.todayEmpty, style: const TextStyle(color: AppColors.muted))
          : Column(
              children: [
                for (final v in visits.take(8))
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.lineSoft))),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 50,
                          child: Text(
                            Formatters.time(v.at),
                            style: const TextStyle(color: AppColors.muted, fontFeatures: [FontFeature.tabularFigures()]),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            v.memberName ?? l.guest,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        KindTag(label: v.kind.label(l), isVip: v.kind.isSubscription),
                        SizedBox(
                          width: 90,
                          child: Text(
                            v.isRepeat ? '${v.method.label(l)} · ${l.repeatEntry}' : v.method.label(l),
                            textAlign: TextAlign.end,
                            style: const TextStyle(color: AppColors.muted, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _PaymentsToday extends StatelessWidget {
  const _PaymentsToday({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final payments = data.paymentsToday;
    return _Section(
      title: l.paymentsTodayTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (payments.isEmpty) Text(l.noPayments, style: const TextStyle(color: AppColors.muted)),
          for (final p in payments.take(8))
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.lineSoft))),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${Formatters.time(p.paidAt)} · ${paymentPurposeLabel(l, p.purpose)} · ${paymentMethodLabel(l, p.method)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  Text(
                    Formatters.money(p.amount),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(l.paymentsCount(payments.length), style: const TextStyle(color: AppColors.muted))),
              Text(context.money(data.revenueToday), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
            ],
          ),
        ],
      ),
    );
  }
}
