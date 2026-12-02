import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/keyboard_dismisser.dart';
import '../l10n/app_localizations.dart';
import 'auth/auth_cubit.dart';
import 'debug/log_tools_button.dart';
import 'di/injection.dart';
import 'locale/locale_cubit.dart';
import 'router/app_routes.dart';

class ProGymApp extends StatelessWidget {
  const ProGymApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<LocaleCubit>()),
        BlocProvider.value(value: sl<AuthCubit>()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) => MaterialApp.router(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
          builder: (context, child) => KeyboardDismisser(
            child: LogToolsOverlay(
              navigatorKey: router.routerDelegate.navigatorKey,
              // Members use the kiosk: no log access there.
              isAllowed: () => router.routerDelegate.currentConfiguration.uri.path != AppRoutes.kiosk,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
