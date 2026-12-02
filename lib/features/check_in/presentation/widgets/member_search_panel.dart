import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../members/presentation/widgets/member_qr_card.dart';
import '../../domain/entities/check_in_outcome.dart';
import '../cubit/check_in_cubit.dart';
import 'decision_labels.dart';

/// Name / phone search with each hit's current access status.
class MemberSearchPanel extends StatefulWidget {
  const MemberSearchPanel({super.key, this.focusNode, this.scrollable = true});

  final FocusNode? focusNode;

  /// `false` when the parent already scrolls (phone layout).
  final bool scrollable;

  @override
  State<MemberSearchPanel> createState() => _MemberSearchPanelState();
}

class _MemberSearchPanelState extends State<MemberSearchPanel> {
  late final _controller = TextEditingController(text: context.read<CheckInCubit>().state.query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<CheckInCubit>();

    return BlocListener<CheckInCubit, CheckInState>(
      listenWhen: (p, c) => p.query != c.query && c.query != _controller.text,
      listener: (_, state) => _controller.text = state.query,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: widget.scrollable ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Text(l.searchLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.muted)),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            focusNode: widget.focusNode,
            onChanged: cubit.queryChanged,
            textInputAction: TextInputAction.search,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: l.searchHint,
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
              suffixIcon: ValueListenableBuilder(
                valueListenable: _controller,
                builder: (_, value, _) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: l.clearSearch,
                        onPressed: cubit.clearQuery,
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.scrollable) const Expanded(child: _Results(scrollable: true)) else const _Results(scrollable: false),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.scrollable});

  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocBuilder<CheckInCubit, CheckInState>(
      buildWhen: (p, c) => p.searchStatus != c.searchStatus || p.candidates != c.candidates || p.busy != c.busy,
      builder: (context, state) {
        return switch (state.searchStatus) {
          SearchStatus.idle => _Message(l.searchTooShort),
          SearchStatus.loading when state.candidates.isEmpty =>
            const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
          SearchStatus.failure => _Message(l.errorGeneric),
          _ when state.candidates.isEmpty => _Message(l.searchNoResults),
          _ => ListView.separated(
              shrinkWrap: !scrollable,
              physics: scrollable ? null : const NeverScrollableScrollPhysics(),
              itemCount: state.candidates.length,
              separatorBuilder: (_, _) => const SizedBox(height: 6),
              itemBuilder: (context, i) => _CandidateTile(candidate: state.candidates[i], enabled: !state.busy),
            ),
        };
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Text(text, style: const TextStyle(color: AppColors.muted, fontSize: 15)),
      );
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({required this.candidate, required this.enabled});

  final CheckInCandidate candidate;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final member = candidate.member;
    final chip = candidate.decision.chip(l);

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(color: AppColors.subtle, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          InitialsAvatar(initials: member.initials),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.fullName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  Formatters.phone(member.phone),
                  style: const TextStyle(fontSize: 13, color: AppColors.muted, fontFeatures: [FontFeature.tabularFigures()]),
                ),
                const SizedBox(height: 6),
                StatusChip(label: chip.label, tone: chip.tone),
              ],
            ),
          ),
          IconButton(
            tooltip: l.actionShowQr,
            onPressed: () => showMemberQrDialog(context, member),
            icon: const Icon(Icons.qr_code_2_rounded, color: AppColors.muted),
          ),
          FilledButton(
            onPressed: enabled ? () => context.read<CheckInCubit>().checkInCandidate(member) : null,
            style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
            child: Text(candidate.decision.rowAction(l)),
          ),
        ],
      ),
    );
  }
}
