import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../core/logging/app_talker.dart';
import '../../features/admins/presentation/admins_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/check_in/presentation/pages/check_in_page.dart';
import '../../features/kiosk/presentation/pages/kiosk_page.dart';
import '../../features/members/presentation/pages/members_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../auth/auth_cubit.dart';
import '../shell/app_shell.dart';
import 'app_routes.dart';

/// Only signed-in admins get past the login screen.
GoRouter createRouter(AuthCubit auth) => GoRouter(
      initialLocation: AppRoutes.checkIn,
      observers: [TalkerRouteObserver(appTalker)],
      refreshListenable: _StreamListenable(auth.stream),
      redirect: (context, state) {
        final at = state.matchedLocation;
        return switch (auth.state) {
          AuthChecking() => at == AppRoutes.splash ? null : AppRoutes.splash,
          AuthSignedOut() => at == AppRoutes.login ? null : AppRoutes.login,
          AuthSignedIn(:final admin) => switch (at) {
              AppRoutes.login || AppRoutes.splash => AppRoutes.checkIn,
              // Screens the admin has no permission for.
              AppRoutes.admins when !canOpenAdmins(admin) => AppRoutes.checkIn,
              AppRoutes.dashboard when !canOpenDashboard(admin) => AppRoutes.checkIn,
              _ => null,
            },
        };
      },
      routes: [
        GoRoute(path: '/', redirect: (_, _) => AppRoutes.checkIn),
        GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
        GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
        GoRoute(path: AppRoutes.kiosk, builder: (_, _) => const KioskPage()),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
          branches: [
            _branch(AppRoutes.checkIn, (_) => const CheckInPage()),
            _branch(AppRoutes.dashboard, (_) => const DashboardPage()),
            _branch(AppRoutes.members, (_) => const MembersPage()),
            _branch(AppRoutes.settings, (_) => const SettingsPage()),
            _branch(AppRoutes.admins, (_) => const AdminsPage()),
          ],
        ),
      ],
    );

StatefulShellBranch _branch(String path, Widget Function(BuildContext context) page) => StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, _) => page(context))],
    );

/// Re-runs the redirect whenever the sign-in state changes.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
