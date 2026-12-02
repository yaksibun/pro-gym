import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/config.dart';
import '../../../../app/di/injection.dart';
import '../../../../app/locale/language_switch.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/time/gym_time.dart';
import '../../../../core/widgets/keep_screen_on.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../check_in/domain/entities/access_decision.dart';
import '../../../check_in/presentation/widgets/decision_labels.dart';
import '../../../check_in/presentation/widgets/qr_scanner_view.dart';
import '../cubit/kiosk_cubit.dart';

class KioskPage extends StatelessWidget {
  const KioskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<KioskCubit>(),
      child: const KeepScreenOn(
        child: Scaffold(
          backgroundColor: AppColors.ink,
          body: SafeArea(child: _KioskView()),
        ),
      ),
    );
  }
}

class _KioskView extends StatelessWidget {
  const _KioskView();

  static const _wideFrom = 900.0;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: const TextStyle(color: AppColors.onDark),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= _wideFrom;
          final header = const _Header();
          if (wide) {
            return Column(
              children: [
                header,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(32, 8, 32, 32),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: const [
                        // Scrolls on short landscape tablets instead of overflowing.
                        Expanded(child: SingleChildScrollView(child: _Main(large: true))),
                        SizedBox(width: 48),
                        SizedBox(width: 448, child: Center(child: _Keypad(keyHeight: 104))),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              header,
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  children: [
                    _Main(large: false),
                    SizedBox(height: 24),
                    _Keypad(keyHeight: 72),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        spacing: 16,
        runSpacing: 12,
        children: [
          // Wraps on a phone instead of running off the screen.
          Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const BrandLogo(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.dark2, borderRadius: BorderRadius.circular(999)),
                child: Text(
                  l.kioskMode,
                  style: const TextStyle(color: AppColors.onDarkMuted, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _LiveClock(),
              const SizedBox(width: 16),
              const LanguageSwitch(height: 44),
              const SizedBox(width: 12),
              IconButton(
                tooltip: l.kioskExit,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.dark2,
                  foregroundColor: AppColors.onDarkMuted,
                  minimumSize: const Size(52, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _exitKiosk(context),
                icon: const Icon(Icons.lock_outline_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _exitKiosk(BuildContext context) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => const _PinDialog());
    if (ok == true && context.mounted) context.go(AppRoutes.checkIn);
  }
}

class _LiveClock extends StatefulWidget {
  const _LiveClock();

  @override
  State<_LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<_LiveClock> {
  late final Timer _timer;
  DateTime _now = GymTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => setState(() => _now = GymTime.now()));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(
        Formatters.time(_now),
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.onDark,
              fontSize: 22,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
      );
}

class _Main extends StatelessWidget {
  const _Main({required this.large});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<KioskCubit>();
    final display = Theme.of(context).textTheme.displaySmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.kioskWelcome, style: display?.copyWith(color: AppColors.onDark, fontSize: large ? 44 : 32)),
        const SizedBox(height: 8),
        Text(l.kioskPrompt, style: TextStyle(fontSize: large ? 20 : 17, color: const Color(0xFFC9CDD6))),
        const SizedBox(height: 24),
        _DigitSlots(large: large),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: large ? 200 : 0),
          child: const _StatusArea(),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF3A3E48)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 132,
                height: 100,
                child: QrScannerView(
                  onCode: cubit.codeScanned,
                  screen: 'kiosk',
                  cameraStorage: sl(),
                  // A kiosk tablet stands facing the members.
                  frontByDefault: true,
                  frameSize: 72,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.kioskOrQr, style: const TextStyle(fontSize: 17, color: Color(0xFFC9CDD6))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DigitSlots extends StatelessWidget {
  const _DigitSlots({required this.large});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final digits = context.select((KioskCubit c) => c.state.digits);
    final entering = context.select((KioskCubit c) => c.state.phase == KioskPhase.entering);
    final width = large ? 96.0 : 64.0;
    final height = large ? 112.0 : 80.0;

    return Semantics(
      label: context.l10n.kioskEnteredDigits,
      value: digits,
      child: Row(
        children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Container(
              width: width,
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.dark1,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  width: 2,
                  color: entering && i == digits.length
                      ? AppColors.scanLine
                      : (i < digits.length ? const Color(0xFF4A4F5C) : const Color(0xFF2C3038)),
                ),
              ),
              child: Text(
                i < digits.length ? digits[i] : '',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppColors.onDark,
                      fontSize: large ? 52 : 36,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusArea extends StatelessWidget {
  const _StatusArea();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<KioskCubit>();
    return BlocBuilder<KioskCubit, KioskState>(
      builder: (context, state) {
        if (state.busy) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(color: AppColors.scanLine),
          );
        }
        final member = state.selected;
        switch (state.phase) {
          case KioskPhase.entering:
            return _Panel(
              color: AppColors.dark1,
              child: Text(l.kioskIdleHint, style: const TextStyle(fontSize: 18, color: Color(0xFFC9CDD6))),
            );

          case KioskPhase.confirming:
            return _Panel(
              color: AppColors.ground,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      InitialsAvatar(initials: member?.initials ?? '', size: 64),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: member?.shortName ?? '',
                            children: [
                              if (member != null && member.number > 0)
                                TextSpan(
                                  text: '  ${l.memberNumber(member.number)}',
                                  style: const TextStyle(fontSize: 20, color: AppColors.muted),
                                ),
                            ],
                          ),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 28),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
                          onPressed: cubit.confirm,
                          child: Text(l.kioskItsMe, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(64),
                            backgroundColor: AppColors.surface,
                          ),
                          onPressed: cubit.reset,
                          child: Text(l.kioskNotMe, style: const TextStyle(fontSize: 18)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );

          case KioskPhase.done:
            // "VIP · 23 kun qoldi" / "Oylik · 7 ta kirish" after this entry.
            final status = switch (state.decision) {
              SubscriptionActive(:final plan, :final daysLeft, :final visitsLeft) ||
              SubscriptionExpiring(:final plan, :final daysLeft, :final visitsLeft) =>
                l.chipPlanLeft(
                  plan.type.label(l),
                  visitsLeft == null ? l.daysLeft(daysLeft) : l.visitsLeftShort(visitsLeft),
                ),
              _ => null,
            };
            return _Panel(
              color: const Color(0xFF0F3A22),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(color: Color(0xFF1F9D55), shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 40),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.kioskEntryRecorded(Formatters.time(state.visitAt ?? GymTime.now())),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: const Color(0xFFD3F5DF), fontSize: 26),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          [
                            l.kioskGoodWorkout(member?.firstName ?? ''),
                            ?status,
                          ].join('\n'),
                          style: const TextStyle(fontSize: 18, color: Color(0xFFA8E2BD), height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ground,
                      foregroundColor: AppColors.ink,
                      minimumSize: const Size(0, 56),
                    ),
                    onPressed: cubit.reset,
                    child: Text(l.kioskNext),
                  ),
                ],
              ),
            );

          case KioskPhase.denied:
          case KioskPhase.notFound:
            final title = state.phase == KioskPhase.notFound
                ? l.kioskNotFound
                : _deniedReason(l, state.decision) ?? l.kioskAskAdmin;
            return _Panel(
              color: const Color(0xFF3A1712),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: const Color(0xFFFFD9D2), fontSize: 26),
                  ),
                  const SizedBox(height: 6),
                  Text(l.kioskAskAdmin, style: const TextStyle(fontSize: 17, color: Color(0xFFF4C2B8))),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ground,
                      foregroundColor: AppColors.ink,
                      minimumSize: const Size(0, 56),
                    ),
                    onPressed: cubit.reset,
                    child: Text(l.kioskRetry),
                  ),
                ],
              ),
            );
        }
      },
    );
  }

  static String? _deniedReason(AppLocalizations l, AccessDecision? decision) => switch (decision) {
        SubscriptionExpired() => l.kioskDeniedExpired,
        VisitsUsedUp() => l.kioskDeniedVisitsUsedUp,
        AlreadyCheckedIn() => l.kioskDeniedAlreadyIn,
        DailyPassRequired() => l.kioskDeniedDaily,
        GymClosed() => l.kioskDeniedClosed,
        DayNotAllowed() => l.kioskDeniedDay,
        _ => null,
      };
}

class _Panel extends StatelessWidget {
  const _Panel({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: child,
      );
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.keyHeight});

  final double keyHeight;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<KioskCubit>();

    Widget key(String label, {VoidCallback? onTap, Widget? icon, String? semantic, bool muted = false}) {
      return Material(
        color: muted ? AppColors.camera : AppColors.dark2,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Semantics(
            button: true,
            label: semantic,
            child: SizedBox(
              height: keyHeight,
              child: Center(
                child: icon ??
                    Text(
                      label,
                      style: muted
                          ? const TextStyle(color: AppColors.onDarkMuted, fontSize: 18, fontWeight: FontWeight.w600)
                          : Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.onDark, fontSize: 38),
                    ),
              ),
            ),
          ),
        ),
      );
    }

    final keys = <Widget>[
      for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9']) key(d, onTap: () => cubit.digitPressed(d)),
      key(l.kioskClear, onTap: cubit.reset, muted: true),
      key('0', onTap: () => cubit.digitPressed('0')),
      key(
        '',
        onTap: cubit.backspace,
        muted: true,
        semantic: l.kioskBackspace,
        icon: const Icon(Icons.backspace_outlined, color: AppColors.onDarkMuted, size: 32),
      ),
    ];

    return Semantics(
      label: l.kioskKeypad,
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.25,
        children: keys,
      ),
    );
  }
}

class _PinDialog extends StatefulWidget {
  const _PinDialog();

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _pin = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _submit() {
    if (_pin.text == AppConfig.kioskExitPin) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _wrong = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.kioskPinTitle),
      content: TextField(
        controller: _pin,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: 4,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          helperText: l.kioskPinHint,
          errorText: _wrong ? l.kioskPinWrong : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.back)),
        FilledButton(onPressed: _submit, child: Text(l.kioskPinConfirm)),
      ],
    );
  }
}
