import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/auth/permission_x.dart';
import '../../../auth/domain/entities/admin_user.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../check_in/presentation/check_in_flow.dart';
import '../../domain/entities/member_overview.dart';
import '../cubit/members_cubit.dart';
import '../member_labels.dart';
import '../widgets/member_detail_panel.dart';
import '../widgets/new_member_dialog.dart';

class MembersPage extends StatelessWidget {
  const MembersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MembersCubit>()..load(),
      child: const _MembersView(),
    );
  }
}

class _MembersView extends StatelessWidget {
  const _MembersView();

  /// List and card side by side from this width.
  static const _wideFrom = 1000.0;

  Future<void> _addMember(BuildContext context) async {
    final cubit = context.read<MembersCubit>();
    final checkInNow = await showNewMemberDialog(context);
    await cubit.load(select: checkInNow?.id);
    if (checkInNow != null && context.mounted) await checkInAndShowResult(context, checkInNow);
    await cubit.load(select: checkInNow?.id);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideFrom;
        return BlocBuilder<MembersCubit, MembersState>(
          builder: (context, state) {
            final list = _MemberList(state: state, wide: wide, onAdd: () => _addMember(context));
            final selected = state.selected;
            if (!wide) return list;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: list),
                SizedBox(
                  width: 400,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(left: BorderSide(color: AppColors.line)),
                    ),
                    child: selected == null
                        ? Center(child: Text(context.l10n.selectMemberHint, style: const TextStyle(color: AppColors.muted)))
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: MemberDetailPanel(
                              overview: selected,
                              today: state.today,
                              onChanged: () => context.read<MembersCubit>().load(select: selected.member.id),
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MemberList extends StatefulWidget {
  const _MemberList({required this.state, required this.wide, required this.onAdd});

  final MembersState state;
  final bool wide;
  final VoidCallback onAdd;

  @override
  State<_MemberList> createState() => _MemberListState();
}

class _MemberListState extends State<_MemberList> {
  late final _search = TextEditingController(text: widget.state.query);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(BuildContext context, MemberOverview overview) {
    final cubit = context.read<MembersCubit>();
    if (widget.wide) {
      cubit.select(overview.member.id);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(overview.member.fullName)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: MemberDetailPanel(overview: overview, today: cubit.state.today, onChanged: cubit.load),
        ),
      ),
    ));
  }

  static String _filterLabel(AppLocalizations l, MemberFilter f) => switch (f) {
        MemberFilter.all => l.filterAll,
        MemberFilter.vipActive => l.filterVipActive,
        MemberFilter.expiring => l.filterExpiring,
        MemberFilter.expired => l.filterExpired,
        MemberFilter.daily => l.filterDaily,
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = widget.state;
    final cubit = context.read<MembersCubit>();
    final visible = state.visible;

    final Widget body = switch (state.status) {
      MembersStatus.loading => const Center(child: CircularProgressIndicator()),
      MembersStatus.failure => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.errorGeneric),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: cubit.load, child: Text(l.retry)),
            ],
          ),
        ),
      MembersStatus.ready when state.members.isEmpty => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.group_add_outlined, size: 48, color: AppColors.muted),
              const SizedBox(height: 12),
              Text(l.membersEmpty, style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 16),
              FilledButton.icon(onPressed: widget.onAdd, icon: const Icon(Icons.person_add_alt_1_outlined), label: Text(l.newMember)),
            ],
          ),
        ),
      MembersStatus.ready when visible.isEmpty =>
        Center(child: Text(l.membersNoMatch, style: const TextStyle(color: AppColors.muted))),
      MembersStatus.ready => RefreshIndicator(
          onRefresh: () => cubit.load(select: state.selectedId),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: visible.length + (widget.wide ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, i) {
              if (widget.wide && i == 0) return const _TableHeader();
              final overview = visible[widget.wide ? i - 1 : i];
              return _MemberRow(
                overview: overview,
                today: state.today,
                wide: widget.wide,
                selected: overview.member.id == state.selectedId,
                onTap: () => _open(context, overview),
              );
            },
          ),
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.navMembers, style: Theme.of(context).textTheme.headlineMedium),
                  Text(l.membersCount(state.members.length), style: const TextStyle(color: AppColors.muted)),
                ],
              ),
              if (context.can(AdminPermission.membersEdit))
                FilledButton.icon(
                  onPressed: widget.onAdd,
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: Text(l.newMember),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            onChanged: cubit.setQuery,
            decoration: InputDecoration(
              hintText: l.membersSearchHint,
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final f in MemberFilter.values) ...[
                ChoiceChip(
                  label: Text('${_filterLabel(l, f)} ${state.count(f)}'),
                  selected: state.filter == f,
                  onSelected: (_) => cubit.setFilter(f),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: body),
      ],
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const style = TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text(l.colMember.toUpperCase(), style: style)),
          Expanded(flex: 3, child: Text(l.colStatus.toUpperCase(), style: style)),
          Expanded(flex: 3, child: Text(l.colEnds.toUpperCase(), style: style)),
          Expanded(flex: 3, child: Text(l.colLastVisit.toUpperCase(), style: style)),
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.overview,
    required this.today,
    required this.wide,
    required this.selected,
    required this.onTap,
  });

  final MemberOverview overview;
  final DateTime today;
  final bool wide;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final member = overview.member;
    final chip = overview.statusOn(today).chip(l);
    final until = overview.vipUntil;
    final lastVisit = lastVisitLabel(l, overview.lastVisitAt, today, lang);

    final identity = Row(
      children: [
        InitialsAvatar(initials: member.initials),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(member.fullName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              Text(
                Formatters.phone(member.phone),
                style: const TextStyle(color: AppColors.muted, fontSize: 13, fontFeatures: [FontFeature.tabularFigures()]),
              ),
            ],
          ),
        ),
      ],
    );

    return Material(
      color: selected ? AppColors.accentSoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? AppColors.accent : AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: wide
              ? Row(
                  children: [
                    Expanded(flex: 5, child: identity),
                    Expanded(flex: 3, child: Align(alignment: Alignment.centerLeft, child: StatusChip(label: chip.label, tone: chip.tone))),
                    Expanded(flex: 3, child: Text(until == null ? '—' : Formatters.dayMonth(until, lang))),
                    Expanded(flex: 3, child: Text(lastVisit, style: const TextStyle(color: AppColors.muted))),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    identity,
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StatusChip(label: chip.label, tone: chip.tone),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${l.colLastVisit}: $lastVisit',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.muted, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
