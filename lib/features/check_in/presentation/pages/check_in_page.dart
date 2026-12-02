import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/auth/permission_x.dart';
import '../../../auth/domain/entities/admin_user.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/keep_screen_on.dart';
import '../../../members/presentation/widgets/new_member_dialog.dart';
import '../cubit/check_in_cubit.dart';
import '../cubit/today_visits_cubit.dart';
import '../widgets/check_in_result_dialog.dart';
import '../widgets/daily_pass_dialog.dart';
import '../widgets/member_search_panel.dart';
import '../widgets/qr_scanner_view.dart';
import '../widgets/today_visits_panel.dart';
import '../widgets/unknown_code_dialog.dart';

class CheckInPage extends StatelessWidget {
  const CheckInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<CheckInCubit>()),
        BlocProvider(create: (_) => sl<TodayVisitsCubit>()..start()),
      ],
      child: const KeepScreenOn(child: _CheckInView()),
    );
  }
}

class _CheckInView extends StatefulWidget {
  const _CheckInView();

  @override
  State<_CheckInView> createState() => _CheckInViewState();
}

class _CheckInViewState extends State<_CheckInView> {
  final _searchFocus = FocusNode();

  /// After the device slept, reload today's list: entries may have been missed.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => context.read<TodayVisitsCubit>().refresh());
  }

  /// Two columns from this width (tablet landscape, desktop).
  static const _wideFrom = 860.0;

  @override
  void dispose() {
    _searchFocus.dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _onState(BuildContext context, CheckInState state) async {
    final cubit = context.read<CheckInCubit>();

    if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.errorGeneric)));
      cubit.errorShown();
    }

    final prompt = state.prompt;
    if (prompt == null) return;
    switch (prompt) {
      case OutcomePrompt(:final outcome):
        await showCheckInResultDialog(context, outcome);
      case UnknownCodePrompt():
        final action = await showUnknownCodeDialog(context);
        if (!context.mounted) return;
        switch (action) {
          case UnknownCodeAction.search:
            _searchFocus.requestFocus();
          case UnknownCodeAction.sellDailyPass:
            await showDailyPassDialog(context);
          case null:
            break;
        }
      case DailyPassPrompt():
        await showDailyPassDialog(context);
    }
    if (context.mounted) cubit.promptClosed();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CheckInCubit, CheckInState>(
      listenWhen: (p, c) => (c.prompt != null && p.prompt != c.prompt) || (c.error != null && p.error != c.error),
      listener: _onState,
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth >= _wideFrom ? _wide(context) : _narrow(context),
      ),
    );
  }

  Widget _wide(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 135,
            child: Column(
              children: [
                const _ScannerCard(height: 220),
                const SizedBox(height: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: MemberSearchPanel(focusNode: _searchFocus),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const _Actions(horizontal: true),
              ],
            ),
          ),
          const SizedBox(width: 24),
          const Expanded(flex: 100, child: TodayVisitsPanel()),
        ],
      ),
    );
  }

  Widget _narrow(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _ScannerCard(height: 240),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: MemberSearchPanel(focusNode: _searchFocus, scrollable: false),
          ),
        ),
        const SizedBox(height: 12),
        const _Actions(horizontal: false),
        const SizedBox(height: 12),
        const TodayVisitsPanel(scrollable: false),
      ],
    );
  }
}

class _ScannerCard extends StatelessWidget {
  const _ScannerCard({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<CheckInCubit>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.scanTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
            const SizedBox(height: 12),
            SizedBox(
              height: height,
              child: QrScannerView(onCode: cubit.codeScanned, screen: 'reception', cameraStorage: sl()),
            ),
            const SizedBox(height: 10),
            Text(
              l.scanHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.horizontal});

  final bool horizontal;

  Future<void> _addMember(BuildContext context) async {
    final member = await showNewMemberDialog(context, admit: true);
    if (member != null && context.mounted) {
      await context.read<CheckInCubit>().checkInCandidate(member);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final newMember = FilledButton.icon(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      onPressed: () => _addMember(context),
      icon: const Icon(Icons.person_add_alt_1_outlined),
      label: Text(l.newMember, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    final sell = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.onDark,
        minimumSize: const Size.fromHeight(56),
      ),
      onPressed: context.read<CheckInCubit>().sellDailyPassRequested,
      icon: const Icon(Icons.payments_outlined),
      label: Text(l.sellDailyPass, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    final kiosk = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56), backgroundColor: AppColors.surface),
      onPressed: () => context.go(AppRoutes.kiosk),
      icon: const Icon(Icons.tablet_android_outlined),
      label: Text(l.openKiosk, maxLines: 1, overflow: TextOverflow.ellipsis),
    );

    final buttons = [
      if (context.can(AdminPermission.membersEdit)) newMember,
      if (context.can(AdminPermission.dailyPass)) sell,
      if (context.can(AdminPermission.kiosk)) kiosk,
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    if (!horizontal) {
      return Column(children: [for (final (i, b) in buttons.indexed) ...[if (i > 0) const SizedBox(height: 10), b]]);
    }
    return Row(
      children: [
        for (final (i, b) in buttons.indexed) ...[if (i > 0) const SizedBox(width: 12), Expanded(child: b)],
      ],
    );
  }
}
