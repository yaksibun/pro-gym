import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../core/logging/app_talker.dart';
import '../../core/time/app_clock.dart';
import '../../features/check_in/data/in_memory_visit_repository.dart';
import '../../features/check_in/data/supabase_visit_repository.dart';
import '../../features/check_in/domain/entities/check_in_outcome.dart';
import '../../features/check_in/domain/repositories/visit_repository.dart';
import '../../features/check_in/domain/services/access_evaluator.dart';
import '../../features/check_in/domain/usecases/check_in_by_code.dart';
import '../../features/check_in/domain/usecases/check_in_member.dart';
import '../../features/check_in/domain/usecases/grant_first_visit.dart';
import '../../features/check_in/domain/usecases/search_check_in_candidates.dart';
import '../../features/check_in/domain/usecases/sell_daily_pass.dart';
import '../../features/check_in/domain/usecases/visit_usecases.dart';
import '../../features/check_in/presentation/cubit/check_in_cubit.dart';
import '../../features/check_in/presentation/cubit/check_in_result_cubit.dart';
import '../../features/check_in/presentation/cubit/daily_pass_cubit.dart';
import '../../features/check_in/presentation/cubit/today_visits_cubit.dart';
import '../../features/check_in/presentation/widgets/scanner_camera_storage.dart';
import '../../features/kiosk/presentation/cubit/kiosk_cubit.dart';
import '../../features/members/data/in_memory_member_repository.dart';
import '../../features/members/data/member_card_repositories.dart';
import '../../features/members/data/member_directories.dart';
import '../../features/members/domain/repositories/member_directory_repository.dart';
import '../../features/members/domain/usecases/member_directory_usecases.dart';
import '../../features/members/presentation/cubit/member_detail_cubit.dart';
import '../../features/members/presentation/cubit/members_cubit.dart';
import '../../features/members/domain/repositories/member_card_repository.dart';
import '../../features/members/domain/usecases/save_member_card.dart';
import '../../features/members/data/supabase_member_repository.dart';
import '../../features/members/domain/repositories/member_repository.dart';
import '../../features/members/domain/usecases/find_member_by_number.dart';
import '../../features/members/domain/usecases/register_member.dart';
import '../../features/members/presentation/cubit/new_member_cubit.dart';
import '../../features/membership/data/in_memory_membership_repositories.dart';
import '../../features/membership/data/supabase_membership_repositories.dart';
import '../../features/membership/domain/repositories/plan_repository.dart';
import '../../features/membership/domain/repositories/subscription_repository.dart';
import '../../features/membership/domain/usecases/get_plans.dart';
import '../../features/membership/domain/usecases/sell_subscription.dart';
import '../../features/payments/data/in_memory_payment_repository.dart';
import '../../features/payments/data/supabase_payment_repository.dart';
import '../../features/payments/domain/repositories/payment_repository.dart';
import '../../features/schedule/data/in_memory_schedule_repository.dart';
import '../../features/schedule/data/supabase_schedule_repository.dart';
import '../../features/schedule/domain/repositories/schedule_repository.dart';
import '../../features/admins/data/admins_repositories.dart';
import '../../features/admins/domain/admins_repository.dart';
import '../../features/admins/presentation/admins_cubit.dart';
import '../../features/auth/data/auth_repositories.dart';
import '../../features/dashboard/domain/get_dashboard.dart';
import '../../features/dashboard/presentation/dashboard_cubit.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/login_cubit.dart';
import '../../features/membership/domain/usecases/save_plan.dart';
import '../../features/schedule/domain/usecases/schedule_usecases.dart';
import '../../features/settings/data/gym_settings_repositories.dart';
import '../../features/settings/domain/gym_settings.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../auth/auth_cubit.dart';
import '../config.dart';
import '../local/default_settings.dart';
import '../locale/locale_cubit.dart';

/// Service locator. Only this composition root knows which implementation
/// stands behind each interface.
final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // Core
  sl.registerSingleton<Talker>(appTalker);
  sl.registerSingleton<AppClock>(const SystemClock());
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<LocaleStorage>(PrefsLocaleStorage(prefs));
  sl.registerSingleton<ScannerCameraStorage>(PrefsScannerCameraStorage(prefs));

  // Data
  if (AppConfig.hasSupabase) {
    _registerSupabaseData(Supabase.instance.client);
  } else {
    _registerLocalData();
  }

  // Auth
  sl
    ..registerLazySingleton(() => GetCurrentAdmin(sl()))
    ..registerLazySingleton(() => SignIn(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(() => WatchSignedOut(sl()))
    ..registerLazySingleton(() => AuthCubit(getCurrentAdmin: sl(), signOut: sl(), watchSignedOut: sl()))
    ..registerFactory(() => LoginCubit(sl()));

  // Dashboard
  sl
    ..registerLazySingleton(() => GetDashboard(visits: sl(), payments: sl(), members: sl(), schedule: sl(), clock: sl()))
    ..registerFactory(() => DashboardCubit(sl()));

  // Admins (super admin)
  sl
    ..registerLazySingleton(() => ListAdmins(sl()))
    ..registerLazySingleton(() => CreateAdmin(sl()))
    ..registerLazySingleton(() => UpdateAdminPermissions(sl()))
    ..registerLazySingleton(() => SetAdminPassword(sl()))
    ..registerLazySingleton(() => DeleteAdmin(sl()))
    ..registerFactory(() => AdminsCubit(
          list: sl(),
          create: sl(),
          updatePermissions: sl(),
          setPassword: sl(),
          delete: sl(),
        ));

  // Settings
  sl
    ..registerLazySingleton(() => GetSchedule(sl()))
    ..registerLazySingleton(() => SaveWeeklySchedule(sl()))
    ..registerLazySingleton(() => SaveSpecialDay(sl()))
    ..registerLazySingleton(() => RemoveSpecialDay(sl()))
    ..registerLazySingleton(() => SavePlan(sl()))
    ..registerLazySingleton(() => GetGymSettings(sl()))
    ..registerLazySingleton(() => SaveGymSettings(sl()))
    ..registerFactory(() => SettingsCubit(
          getSchedule: sl(),
          getPlans: sl(),
          getGymSettings: sl(),
          saveWeek: sl(),
          savePlan: sl(),
          saveGymSettings: sl(),
          saveSpecialDay: sl(),
          removeSpecialDay: sl(),
        ));

  // Domain services
  sl.registerLazySingleton(() => AccessEvaluator(
        subscriptions: sl(),
        plans: sl(),
        visits: sl(),
        schedule: sl(),
        clock: sl(),
        settings: sl(),
      ));

  // Use cases
  sl
    ..registerLazySingleton(() => CheckInMember(members: sl(), evaluator: sl(), visits: sl(), clock: sl()))
    ..registerLazySingleton(() => CheckInByCode(members: sl(), checkInMember: sl()))
    ..registerLazySingleton(() => SearchCheckInCandidates(members: sl(), evaluator: sl()))
    ..registerLazySingleton(() => SellDailyPass(members: sl(), plans: sl(), payments: sl(), visits: sl(), clock: sl()))
    ..registerLazySingleton(
      () => SellSubscription(members: sl(), subscriptions: sl(), plans: sl(), payments: sl(), visits: sl(), clock: sl()),
    )
    ..registerLazySingleton(() => RegisterMember(members: sl(), sellSubscription: sl()))
    ..registerLazySingleton(() => GrantFirstVisit(visits: sl(), settings: sl(), clock: sl()))
    ..registerLazySingleton(() => SaveMemberCard(sl()))
    ..registerLazySingleton(() => ListMembers(sl()))
    ..registerLazySingleton(() => GetMemberDetail(subscriptions: sl(), visits: sl(), payments: sl()))
    ..registerLazySingleton(() => UpdateMember(sl()))
    ..registerLazySingleton(() => CancelVisit(sl()))
    ..registerLazySingleton(() => WatchVisitsOn(sl()))
    ..registerLazySingleton(() => FindMemberByNumber(sl()))
    ..registerLazySingleton(() => GetPlans(sl()));

  // Presentation — a fresh cubit per screen or dialog.
  sl
    ..registerLazySingleton(() => LocaleCubit(sl()))
    ..registerFactory(() => CheckInCubit(search: sl(), checkInMember: sl(), checkInByCode: sl(), clock: sl()))
    ..registerFactory(() => TodayVisitsCubit(sl(), sl()))
    ..registerFactory(() => DailyPassCubit(getPlans: sl(), sellDailyPass: sl()))
    ..registerFactoryParam<NewMemberCubit, bool, void>(
      (admit, _) => NewMemberCubit(
        getPlans: sl(),
        getGymSettings: sl(),
        registerMember: sl(),
        grantFirstVisit: sl(),
        sellDailyPass: sl(),
        admit: admit,
      ),
    )
    ..registerFactory(() => MembersCubit(sl(), sl()))
    ..registerFactoryParam<MemberDetailCubit, String, void>(
      (memberId, _) => MemberDetailCubit(memberId, getDetail: sl(), sellSubscription: sl(), updateMember: sl()),
    )
    ..registerFactoryParam<CheckInResultCubit, CheckInOutcome, void>(
      (outcome, _) => CheckInResultCubit(
        outcome,
        checkInMember: sl(),
        sellSubscription: sl(),
        sellDailyPass: sl(),
        grantFirstVisit: sl(),
        cancelVisit: sl(),
      ),
    )
    ..registerFactory(() => KioskCubit(findByNumber: sl(), checkInMember: sl(), checkInByCode: sl(), clock: sl()));
}

void _registerSupabaseData(SupabaseClient db) {
  sl
    ..registerLazySingleton<AuthRepository>(() => SupabaseAuthRepository(db))
    ..registerLazySingleton<AdminsRepository>(() => SupabaseAdminsRepository(db))
    ..registerLazySingleton<MemberRepository>(() => SupabaseMemberRepository(db))
    ..registerLazySingleton<MemberCardRepository>(() => SupabaseMemberCardRepository(db))
    ..registerLazySingleton<MemberDirectoryRepository>(() => SupabaseMemberDirectory(db))
    ..registerLazySingleton<PlanRepository>(() => SupabasePlanRepository(db))
    ..registerLazySingleton<GymSettingsRepository>(() => SupabaseGymSettingsRepository(db))
    ..registerLazySingleton<SubscriptionRepository>(() => SupabaseSubscriptionRepository(db))
    ..registerLazySingleton<ScheduleRepository>(() => SupabaseScheduleRepository(db))
    ..registerLazySingleton<VisitRepository>(() => SupabaseVisitRepository(db))
    ..registerLazySingleton<PaymentRepository>(() => SupabasePaymentRepository(db));
}

/// No Supabase keys: an empty gym kept in memory (lost on restart).
void _registerLocalData() {
  final members = InMemoryMemberRepository();
  final subscriptions = InMemorySubscriptionRepository();
  final visits = InMemoryVisitRepository();
  sl
    ..registerLazySingleton<AuthRepository>(() => const LocalAuthRepository())
    ..registerLazySingleton<AdminsRepository>(() => const LocalAdminsRepository())
    ..registerSingleton<MemberRepository>(members)
    ..registerLazySingleton<MemberCardRepository>(() => const NoopMemberCardRepository())
    ..registerLazySingleton<MemberDirectoryRepository>(() => InMemoryMemberDirectory(members, subscriptions, visits))
    ..registerLazySingleton<PlanRepository>(() => InMemoryPlanRepository(DefaultSettings.plans))
    ..registerLazySingleton<GymSettingsRepository>(InMemoryGymSettingsRepository.new)
    ..registerSingleton<SubscriptionRepository>(subscriptions)
    ..registerLazySingleton<ScheduleRepository>(() => InMemoryScheduleRepository(DefaultSettings.schedule))
    ..registerSingleton<VisitRepository>(visits)
    ..registerLazySingleton<PaymentRepository>(InMemoryPaymentRepository.new);
}
