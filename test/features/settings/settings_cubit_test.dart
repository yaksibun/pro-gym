import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/error/failure.dart';
import 'package:pro_gym/features/membership/data/in_memory_membership_repositories.dart';
import 'package:pro_gym/features/membership/domain/entities/plan.dart';
import 'package:pro_gym/features/membership/domain/usecases/get_plans.dart';
import 'package:pro_gym/features/membership/domain/usecases/save_plan.dart';
import 'package:pro_gym/features/schedule/data/in_memory_schedule_repository.dart';
import 'package:pro_gym/features/schedule/domain/entities/work_schedule.dart';
import 'package:pro_gym/features/schedule/domain/usecases/schedule_usecases.dart';
import 'package:pro_gym/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:pro_gym/features/settings/data/gym_settings_repositories.dart';
import 'package:pro_gym/features/settings/domain/gym_settings.dart';

import '../../helpers/fixtures.dart';

void main() {
  late InMemoryScheduleRepository scheduleRepo;
  late InMemoryPlanRepository planRepo;
  late InMemoryGymSettingsRepository gymRepo;
  late SettingsCubit cubit;

  setUp(() async {
    scheduleRepo = InMemoryScheduleRepository(schedule);
    planRepo = InMemoryPlanRepository(plans);
    gymRepo = InMemoryGymSettingsRepository();
    cubit = SettingsCubit(
      getSchedule: GetSchedule(scheduleRepo),
      getPlans: GetPlans(planRepo),
      getGymSettings: GetGymSettings(gymRepo),
      saveWeek: SaveWeeklySchedule(scheduleRepo),
      savePlan: SavePlan(planRepo),
      saveGymSettings: SaveGymSettings(gymRepo),
      saveSpecialDay: SaveSpecialDay(scheduleRepo),
      removeSpecialDay: RemoveSpecialDay(scheduleRepo),
    );
    await cubit.load();
  });

  tearDown(() => cubit.close());

  test('loads the week and the plans, nothing to save yet', () {
    expect(cubit.state.status, SettingsStatus.ready);
    expect(cubit.state.openDays, 6);
    expect(cubit.state.isDirty, isFalse);
  });

  test('opening Sunday and changing a price is saved to the repositories', () async {
    cubit
      ..setDayOpen(DateTime.sunday, true)
      ..setCloses(DateTime.sunday, const Duration(hours: 16))
      ..updatePlan(cubit.state.plans.firstWhere((p) => p.type == PlanType.vip).copyWith(priceMale: 400000, priceFemale: 300000));
    expect(cubit.state.isDirty, isTrue);

    await cubit.save();

    expect(cubit.state.isDirty, isFalse);
    expect(cubit.state.saveCount, 1);
    final saved = (await scheduleRepo.get()).valueOrNull!;
    expect(saved.weekly[DateTime.sunday], const OpeningHours(opens: Duration(hours: 7), closes: Duration(hours: 16)));
    final vip = (await planRepo.getAll()).valueOrNull!.firstWhere((p) => p.type == PlanType.vip);
    expect([vip.priceMale, vip.priceFemale], [400000, 300000]);
  });

  test('closing before opening is rejected and nothing is saved', () async {
    cubit.setCloses(DateTime.monday, const Duration(hours: 6));

    await cubit.save();

    expect(cubit.state.failure, const ValidationFailure(ValidationReason.hoursInvalid));
    expect(cubit.state.isDirty, isTrue);
    final saved = (await scheduleRepo.get()).valueOrNull!;
    expect(saved.weekly[DateTime.monday]!.closes, const Duration(hours: 22));
  });

  test('a plan without a price or without days is rejected', () async {
    final daily = cubit.state.plans.firstWhere((p) => p.type == PlanType.daily);
    cubit.updatePlan(daily.copyWith(priceMale: 0));
    await cubit.save();
    expect(cubit.state.failure, const ValidationFailure(ValidationReason.priceInvalid));

    cubit.updatePlan(daily.copyWith(allowedWeekdays: {}));
    await cubit.save();
    expect(cubit.state.failure, const ValidationFailure(ValidationReason.weekdaysEmpty));
  });

  test('special days are added and removed right away', () async {
    final newYear = SpecialDay(date: DateTime(2027, 1, 1), note: 'Yangi yil');
    await cubit.addSpecialDay(newYear);
    expect((await scheduleRepo.get()).valueOrNull!.hoursOn(DateTime(2027, 1, 1)), isNull);
    expect(cubit.state.specialDays, [newYear]);

    await cubit.removeSpecialDay(newYear);
    expect(cubit.state.specialDays, isEmpty);
    expect((await scheduleRepo.get()).valueOrNull!.specialDays, isEmpty);
  });
}
