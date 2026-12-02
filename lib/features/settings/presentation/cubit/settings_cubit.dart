import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/usecases/get_plans.dart';
import '../../../membership/domain/usecases/save_plan.dart';
import '../../../schedule/domain/entities/work_schedule.dart';
import '../../../schedule/domain/usecases/schedule_usecases.dart';
import '../../domain/gym_settings.dart';

enum SettingsStatus { loading, ready, saving, loadFailed }

class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.loading,
    this.week = const {},
    this.savedWeek = const {},
    this.plans = const [],
    this.savedPlans = const [],
    this.specialDays = const [],
    this.gym = const GymSettings(),
    this.savedGym = const GymSettings(),
    this.failure,
    this.saveCount = 0,
  });

  final SettingsStatus status;

  /// Being edited; [savedWeek] / [savedPlans] are what the database has.
  final Map<int, OpeningHours?> week;
  final Map<int, OpeningHours?> savedWeek;
  final List<Plan> plans;
  final List<Plan> savedPlans;

  /// Saved immediately on add/remove, so no draft.
  final List<SpecialDay> specialDays;

  /// Gym switches being edited; [savedGym] is what the database has.
  final GymSettings gym;
  final GymSettings savedGym;
  final Failure? failure;

  /// Goes up after each successful save (for the "Saqlandi" message).
  final int saveCount;

  bool get isDirty => !mapEquals(week, savedWeek) || !listEquals(plans, savedPlans) || gym != savedGym;
  int get openDays => week.values.where((h) => h != null).length;

  SettingsState copyWith({
    SettingsStatus? status,
    Map<int, OpeningHours?>? week,
    Map<int, OpeningHours?>? savedWeek,
    List<Plan>? plans,
    List<Plan>? savedPlans,
    List<SpecialDay>? specialDays,
    GymSettings? gym,
    GymSettings? savedGym,
    Failure? failure,
    bool clearFailure = false,
    int? saveCount,
  }) =>
      SettingsState(
        status: status ?? this.status,
        week: week ?? this.week,
        savedWeek: savedWeek ?? this.savedWeek,
        plans: plans ?? this.plans,
        savedPlans: savedPlans ?? this.savedPlans,
        specialDays: specialDays ?? this.specialDays,
        gym: gym ?? this.gym,
        savedGym: savedGym ?? this.savedGym,
        failure: clearFailure ? null : (failure ?? this.failure),
        saveCount: saveCount ?? this.saveCount,
      );

  @override
  List<Object?> get props =>
      [status, week, savedWeek, plans, savedPlans, specialDays, gym, savedGym, failure, saveCount];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required this._getSchedule,
    required this._getPlans,
    required this._getGymSettings,
    required this._saveWeek,
    required this._savePlan,
    required this._saveGymSettings,
    required this._saveSpecialDay,
    required this._removeSpecialDay,
  }) : super(const SettingsState());

  final GetSchedule _getSchedule;
  final GetPlans _getPlans;
  final GetGymSettings _getGymSettings;
  final SaveWeeklySchedule _saveWeek;
  final SavePlan _savePlan;
  final SaveGymSettings _saveGymSettings;
  final SaveSpecialDay _saveSpecialDay;
  final RemoveSpecialDay _removeSpecialDay;

  static const defaultHours = OpeningHours(opens: Duration(hours: 7), closes: Duration(hours: 22));

  Future<void> load() async {
    emit(state.copyWith(status: SettingsStatus.loading, clearFailure: true));
    final (schedule, plans, gym) = await (_getSchedule(), _getPlans(), _getGymSettings()).wait;
    if (isClosed) return;
    if (schedule case Err(:final failure)) return emit(state.copyWith(status: SettingsStatus.loadFailed, failure: failure));
    if (plans case Err(:final failure)) return emit(state.copyWith(status: SettingsStatus.loadFailed, failure: failure));
    if (gym case Err(:final failure)) return emit(state.copyWith(status: SettingsStatus.loadFailed, failure: failure));

    final s = schedule.valueOrNull!;
    final week = {for (var d = 1; d <= 7; d++) d: s.weekly[d]};
    final list = [...plans.valueOrNull!]..sort((a, b) => a.type.index.compareTo(b.type.index));
    emit(state.copyWith(
      status: SettingsStatus.ready,
      week: week,
      savedWeek: week,
      plans: list,
      savedPlans: list,
      specialDays: [...s.specialDays]..sort((a, b) => a.date.compareTo(b.date)),
      gym: gym.valueOrNull,
      savedGym: gym.valueOrNull,
    ));
  }

  void setDayOpen(int weekday, bool open) {
    final previous = state.savedWeek[weekday];
    _setDay(weekday, open ? (previous ?? defaultHours) : null);
  }

  void setOpens(int weekday, Duration opens) {
    final hours = state.week[weekday] ?? defaultHours;
    _setDay(weekday, OpeningHours(opens: opens, closes: hours.closes));
  }

  void setCloses(int weekday, Duration closes) {
    final hours = state.week[weekday] ?? defaultHours;
    _setDay(weekday, OpeningHours(opens: hours.opens, closes: closes));
  }

  void _setDay(int weekday, OpeningHours? hours) =>
      emit(state.copyWith(week: {...state.week, weekday: hours}, clearFailure: true));

  void setFirstVisitFree(bool on) =>
      emit(state.copyWith(gym: state.gym.copyWith(firstVisitFree: on), clearFailure: true));

  void updatePlan(Plan plan) => emit(state.copyWith(
        plans: [for (final p in state.plans) p.id == plan.id ? plan : p],
        clearFailure: true,
      ));

  Future<void> save() async {
    if (!state.isDirty || state.status == SettingsStatus.saving) return;

    // Check everything first so nothing is half-saved.
    final problem = SaveWeeklySchedule.validate(state.week) ??
        state.plans.map(SavePlan.validate).whereType<ValidationReason>().firstOrNull;
    if (problem != null) return emit(state.copyWith(failure: ValidationFailure(problem)));

    emit(state.copyWith(status: SettingsStatus.saving, clearFailure: true));
    if (!mapEquals(state.week, state.savedWeek)) {
      final result = await _saveWeek(state.week);
      if (result case Err(:final failure)) return _failed(failure);
    }
    for (final plan in state.plans) {
      if (state.savedPlans.contains(plan)) continue;
      final result = await _savePlan(plan);
      if (result case Err(:final failure)) return _failed(failure);
    }
    if (state.gym != state.savedGym) {
      final result = await _saveGymSettings(state.gym);
      if (result case Err(:final failure)) return _failed(failure);
    }
    if (isClosed) return;
    emit(state.copyWith(
      status: SettingsStatus.ready,
      savedWeek: state.week,
      savedPlans: state.plans,
      savedGym: state.gym,
      saveCount: state.saveCount + 1,
    ));
  }

  Future<void> addSpecialDay(SpecialDay day) async {
    final result = await _saveSpecialDay(day);
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(state.copyWith(failure: failure)),
      ok: (_) => emit(state.copyWith(
        specialDays: [
          ...state.specialDays.where((d) => d.date != day.date),
          day,
        ]..sort((a, b) => a.date.compareTo(b.date)),
        clearFailure: true,
      )),
    );
  }

  Future<void> removeSpecialDay(SpecialDay day) async {
    final result = await _removeSpecialDay(day.date);
    if (isClosed) return;
    result.fold(
      err: (failure) => emit(state.copyWith(failure: failure)),
      ok: (_) => emit(state.copyWith(specialDays: state.specialDays.where((d) => d != day).toList())),
    );
  }

  void _failed(Failure failure) {
    if (!isClosed) emit(state.copyWith(status: SettingsStatus.ready, failure: failure));
  }
}
