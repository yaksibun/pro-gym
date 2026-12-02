import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/auth/auth_cubit.dart';
import '../../../../app/di/injection.dart';
import '../../../../app/locale/language_switch.dart';
import '../../../../core/time/gym_time.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/time/date_x.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/admin_user.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../schedule/domain/entities/work_schedule.dart';
import '../cubit/settings_cubit.dart';
import '../../../check_in/presentation/widgets/decision_labels.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsCubit>()..load(),
      child: const _SettingsView(),
    );
  }
}

String _failureText(AppLocalizations l, Failure failure) => switch (failure) {
      ValidationFailure(reason: ValidationReason.hoursInvalid) => l.validationHoursInvalid,
      ValidationFailure(reason: ValidationReason.priceInvalid) => l.validationPriceInvalid,
      ValidationFailure(reason: ValidationReason.durationInvalid) => l.validationDurationInvalid,
      ValidationFailure(reason: ValidationReason.weekdaysEmpty) => l.validationWeekdaysEmpty,
      ValidationFailure(reason: ValidationReason.visitsInvalid) => l.validationVisitsInvalid,
      _ => l.errorGeneric,
    };

Future<Duration?> _pickTime(BuildContext context, Duration initial) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initial.inHours, minute: initial.inMinutes % 60),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
  );
  return picked == null ? null : Duration(hours: picked.hour, minutes: picked.minute);
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  static const _wideFrom = 980.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final admin = context.select((AuthCubit c) => c.admin);
    final canEdit = admin?.can(AdminPermission.settingsEdit) ?? false;
    // Prices and the free visit are the owner's decision.
    final canEditPrices = admin?.isSuper ?? false;

    return BlocConsumer<SettingsCubit, SettingsState>(
      listenWhen: (p, c) => c.saveCount > p.saveCount,
      listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.savedToast))),
      builder: (context, state) {
        final cubit = context.read<SettingsCubit>();
        if (state.status == SettingsStatus.loading) return const Center(child: CircularProgressIndicator());
        if (state.status == SettingsStatus.loadFailed) {
          return Center(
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

        final saving = state.status == SettingsStatus.saving;
        final failure = state.failure;
        final left = [
          _ScheduleCard(state: state, canEdit: canEdit),
          const SizedBox(height: 16),
          _SpecialDaysCard(days: state.specialDays, canEdit: canEdit),
        ];
        final right = [
          Text(l.sectionPlans, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (!canEditPrices) ...[
            Text(l.pricesSuperOnly, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 12),
          ],
          for (final plan in state.plans) ...[
            _PlanCard(key: ValueKey(plan.id), plan: plan, canEdit: canEditPrices, onChanged: cubit.updatePlan),
            const SizedBox(height: 16),
          ],
          _FirstVisitCard(on: state.gym.firstVisitFree, canEdit: canEditPrices, onChanged: cubit.setFirstVisitFree),
          const SizedBox(height: 16),
          if (admin != null) _AccountCard(admin: admin),
        ];

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Text(l.settingsTitle, style: Theme.of(context).textTheme.headlineMedium),
                FilledButton(
                  onPressed: (canEdit || canEditPrices) && state.isDirty && !saving ? cubit.save : null,
                  child: saving
                      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : Text(l.saveChanges),
                ),
              ],
            ),
            if (!canEdit && !canEditPrices) ...[
              const SizedBox(height: 8),
              Text(l.settingsReadOnly, style: const TextStyle(color: AppColors.muted)),
            ],
            if (failure != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: StatusTone.danger.bg, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  _failureText(l, failure),
                  style: TextStyle(color: StatusTone.danger.fg, fontWeight: FontWeight.w600),
                ),
              ),
            ],
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth >= _wideFrom
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: Column(children: left)),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: right)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [...left, const SizedBox(height: 24), ...right],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.state, required this.canEdit});

  final SettingsState state;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final cubit = context.read<SettingsCubit>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(l.sectionSchedule, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
                Text(l.openDaysCount(state.openDays), style: const TextStyle(color: AppColors.muted)),
              ],
            ),
            const SizedBox(height: 8),
            for (var day = 1; day <= 7; day++) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Switch(
                      value: state.week[day] != null,
                      onChanged: canEdit ? (open) => cubit.setDayOpen(day, open) : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          SizedBox(
                            width: 120,
                            child: Text(Formatters.weekday(day, lang), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          ),
                          if (state.week[day] case final hours?)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _TimeButton(
                                  label: l.opensAt,
                                  value: hours.opens,
                                  onPicked: canEdit ? (t) => cubit.setOpens(day, t) : null,
                                ),
                                const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('–')),
                                _TimeButton(
                                  label: l.closesAt,
                                  value: hours.closes,
                                  onPicked: canEdit ? (t) => cubit.setCloses(day, t) : null,
                                ),
                              ],
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: AppColors.ground, borderRadius: BorderRadius.circular(8)),
                              child: Text(l.dayOff, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(l.scheduleHint, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({required this.label, required this.value, required this.onPicked});

  final String label;
  final Duration value;
  final ValueChanged<Duration>? onPicked;

  @override
  Widget build(BuildContext context) {
    final onPicked = this.onPicked;
    return Semantics(
      label: label,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size(76, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
        onPressed: onPicked == null
            ? null
            : () async {
                final picked = await _pickTime(context, value);
                if (picked != null) onPicked(picked);
              },
        child: Text(Formatters.clock(value), style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()])),
      ),
    );
  }
}

class _SpecialDaysCard extends StatelessWidget {
  const _SpecialDaysCard({required this.days, required this.canEdit});

  final List<SpecialDay> days;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final cubit = context.read<SettingsCubit>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.sectionSpecialDays, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
            const SizedBox(height: 4),
            Text(l.specialDaysHint, style: const TextStyle(color: AppColors.muted, fontSize: 14)),
            const SizedBox(height: 8),
            if (days.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l.noSpecialDays, style: const TextStyle(color: AppColors.muted)),
              ),
            for (final day in days) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(Formatters.weekdayDayMonth(day.date, lang), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          Text(
                            [
                              if (day.hours case final h?)
                                '${l.specialShort} · ${Formatters.clock(h.opens)}–${Formatters.clock(h.closes)}'
                              else
                                l.specialClosedAllDay,
                              if (day.note case final note? when note.isNotEmpty) note,
                            ].join(' · '),
                            style: const TextStyle(color: AppColors.muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: day.hours == null ? StatusTone.neutral.bg : StatusTone.warning.bg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        day.hours == null ? l.specialClosed : l.specialShort,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: day.hours == null ? StatusTone.neutral.fg : StatusTone.warning.fg,
                        ),
                      ),
                    ),
                    if (canEdit)
                      IconButton(
                        tooltip: l.removeDay,
                        onPressed: () => cubit.removeSpecialDay(day),
                        icon: const Icon(Icons.delete_outline, color: AppColors.muted),
                      ),
                  ],
                ),
              ),
            ],
            if (canEdit) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final day = await showDialog<SpecialDay>(context: context, builder: (_) => const _SpecialDayDialog());
                  if (day != null) await cubit.addSpecialDay(day);
                },
                icon: const Icon(Icons.add),
                label: Text(l.addDay),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SpecialDayDialog extends StatefulWidget {
  const _SpecialDayDialog();

  @override
  State<_SpecialDayDialog> createState() => _SpecialDayDialogState();
}

class _SpecialDayDialogState extends State<_SpecialDayDialog> {
  late DateTime _date = GymTime.now().dateOnly.addDays(1);
  bool _closed = true;
  Duration _opens = const Duration(hours: 7);
  Duration _closes = const Duration(hours: 18);
  final _note = TextEditingController();
  bool _hoursInvalid = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = GymTime.now().dateOnly;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: today,
      lastDate: today.addDays(730),
    );
    if (picked != null) setState(() => _date = picked.dateOnly);
  }

  void _submit() {
    if (!_closed && _closes <= _opens) return setState(() => _hoursInvalid = true);
    final note = _note.text.trim();
    Navigator.of(context).pop(SpecialDay(
      date: _date,
      hours: _closed ? null : OpeningHours(opens: _opens, closes: _closes),
      note: note.isEmpty ? null : note,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.addDay),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.dateLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event),
              label: Text(Formatters.weekdayDayMonth(_date, context.languageCode)),
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: true, label: Text(l.specialClosed)),
                ButtonSegment(value: false, label: Text(l.specialShort)),
              ],
              selected: {_closed},
              onSelectionChanged: (s) => setState(() => _closed = s.first),
            ),
            if (!_closed) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  _TimeButton(label: l.opensAt, value: _opens, onPicked: (t) => setState(() => _opens = t)),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('–')),
                  _TimeButton(label: l.closesAt, value: _closes, onPicked: (t) => setState(() => _closes = t)),
                ],
              ),
              if (_hoursInvalid) ...[
                const SizedBox(height: 6),
                Text(l.validationHoursInvalid, style: TextStyle(color: StatusTone.danger.fg)),
              ],
            ],
            const SizedBox(height: 12),
            TextField(controller: _note, decoration: InputDecoration(labelText: l.noteLabel)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.cancel)),
        FilledButton(onPressed: _submit, child: Text(l.add)),
      ],
    );
  }
}

class _PlanCard extends StatefulWidget {
  const _PlanCard({super.key, required this.plan, required this.canEdit, required this.onChanged});

  final Plan plan;
  final bool canEdit;
  final ValueChanged<Plan> onChanged;

  @override
  State<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<_PlanCard> {
  late final _priceMale = TextEditingController(text: '${widget.plan.priceMale}');
  late final _priceFemale = TextEditingController(text: '${widget.plan.priceFemale}');
  late final _duration = TextEditingController(text: '${widget.plan.durationDays ?? ''}');
  late final _visits = TextEditingController(text: '${widget.plan.visitsPerPeriod ?? ''}');

  @override
  void dispose() {
    _priceMale.dispose();
    _priceFemale.dispose();
    _duration.dispose();
    _visits.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.languageCode;
    final plan = widget.plan;
    final type = plan.type;
    final edit = widget.canEdit;
    final currency = l.money('').trim();

    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
        );

    Widget numberField(TextEditingController c, ValueChanged<int> onChanged, {String? suffix, int maxLength = 9}) =>
        TextField(
          controller: c,
          enabled: edit,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(maxLength)],
          onChanged: (v) => onChanged(int.tryParse(v) ?? 0),
          decoration: InputDecoration(suffixText: suffix),
        );

    Widget column(String title, Widget field) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [label(title), field]);

    final (tagBg, tagFg, title) = switch (type) {
      PlanType.daily => (AppColors.accentSoft, AppColors.accentText, l.planDailyTitle),
      PlanType.monthly => (AppColors.lineSoft, AppColors.ink, l.planMonthlyTitle),
      PlanType.vip => (AppColors.ink, AppColors.onDark, l.planVipTitle),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(6)),
                  child: Text(
                    type.label(l),
                    style: TextStyle(color: tagFg, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: column(
                    l.pricesMale,
                    numberField(_priceMale, (v) => widget.onChanged(plan.copyWith(priceMale: v)), suffix: currency),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: column(
                    l.pricesFemale,
                    numberField(_priceFemale, (v) => widget.onChanged(plan.copyWith(priceFemale: v)), suffix: currency),
                  ),
                ),
              ],
            ),
            if (plan.isSubscription) ...[
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: column(
                      l.durationLabel,
                      numberField(
                        _duration,
                        (v) => widget.onChanged(plan.copyWith(durationDays: v)),
                        suffix: l.daysUnit,
                        maxLength: 3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: type == PlanType.monthly
                        ? column(
                            l.visitsPerPeriodLabel,
                            numberField(
                              _visits,
                              (v) => widget.onChanged(plan.copyWith(visitsPerPeriod: v)),
                              suffix: l.visitsUnit,
                              maxLength: 3,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              if (type == PlanType.monthly) ...[
                const SizedBox(height: 6),
                Text(l.visitsPerPeriodHint, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ],
            ],
            const SizedBox(height: 16),
            label(l.allowedDaysLabel),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var day = 1; day <= 7; day++)
                  FilterChip(
                    label: Text(Formatters.weekday(day, lang, short: true)),
                    selected: plan.allowedWeekdays.contains(day),
                    onSelected: edit
                        ? (on) => widget.onChanged(plan.copyWith(
                              allowedWeekdays: on ? {...plan.allowedWeekdays, day} : ({...plan.allowedWeekdays}..remove(day)),
                            ))
                        : null,
                  ),
              ],
            ),
            if (plan.isSubscription) ...[
              const SizedBox(height: 16),
              label(l.visitsPerDayLabel),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(l.visitsOnce)),
                  ButtonSegment(value: false, label: Text(l.visitsUnlimited)),
                ],
                selected: {plan.visitsPerDay != null},
                onSelectionChanged: edit
                    ? (s) => widget.onChanged(s.first ? plan.copyWith(visitsPerDay: 1) : plan.copyWith(unlimitedVisits: true))
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FirstVisitCard extends StatelessWidget {
  const _FirstVisitCard({required this.on, required this.canEdit, required this.onChanged});

  final bool on;
  final bool canEdit;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        value: on,
        onChanged: canEdit ? onChanged : null,
        title: Text(l.firstVisitFreeTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(l.firstVisitFreeBody, style: const TextStyle(color: AppColors.muted, height: 1.4)),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.admin});

  final AdminUser admin;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.sectionAccount, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            Row(
              children: [
                InitialsAvatar(initials: admin.initials, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(admin.fullName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      Text(
                        [admin.isSuper ? l.roleSuperAdmin : l.roleAdmin, ?admin.email].join(' · '),
                        style: const TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text(l.languageLabel, style: const TextStyle(fontWeight: FontWeight.w600))),
                const LanguageSwitch(onDark: false),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: StatusTone.danger.fg),
              onPressed: () => context.read<AuthCubit>().signOut(),
              icon: const Icon(Icons.logout),
              label: Text(l.signOut),
            ),
          ],
        ),
      ),
    );
  }
}
