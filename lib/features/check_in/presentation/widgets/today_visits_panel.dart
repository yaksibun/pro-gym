import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/time/gym_time.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/visit.dart';
import '../cubit/today_visits_cubit.dart';
import 'decision_labels.dart';

class TodayVisitsPanel extends StatelessWidget {
  const TodayVisitsPanel({super.key, this.scrollable = true});

  /// `false` when the parent already scrolls (phone layout).
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: BlocBuilder<TodayVisitsCubit, TodayVisitsState>(
          builder: (context, state) {
            final list = state.visits.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      state.loaded ? l.todayEmpty : '',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: !scrollable,
                    physics: scrollable ? null : const NeverScrollableScrollPhysics(),
                    itemCount: state.visits.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) => _VisitRow(visit: state.visits[i]),
                  );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: scrollable ? MainAxisSize.max : MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(child: Text(l.todayTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20))),
                    Text(
                      Formatters.dayMonth(GymTime.now(), context.languageCode),
                      style: const TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _Counter(label: l.todayTotal, value: state.total)),
                    const SizedBox(width: 8),
                    Expanded(child: _Counter(label: l.kindSubscription, value: state.subscribers)),
                    const SizedBox(width: 8),
                    Expanded(child: _Counter(label: l.kindDaily, value: state.daily)),
                  ],
                ),
                const SizedBox(height: 8),
                if (scrollable) Expanded(child: list) else list,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: AppColors.ground, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 28,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
  }
}

class _VisitRow extends StatelessWidget {
  const _VisitRow({required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final method = visit.isRepeat ? '${visit.method.label(l)} · ${l.repeatEntry}' : visit.method.label(l);
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              Formatters.time(visit.at),
              style: const TextStyle(color: AppColors.muted, fontSize: 14, fontFeatures: [FontFeature.tabularFigures()]),
            ),
          ),
          Expanded(
            child: Text(
              visit.memberName ?? l.guest,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          KindTag(label: visit.kind.label(l), isVip: visit.kind.isSubscription),
          SizedBox(
            width: 92,
            child: Text(
              method,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
