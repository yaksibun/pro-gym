import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:talker_bloc_logger/talker_bloc_logger.dart';

import 'app/app.dart';
import 'app/auth/auth_cubit.dart';
import 'app/config.dart';
import 'app/di/injection.dart';
import 'app/router/app_router.dart';
import 'core/logging/app_talker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installLogging();
  await initializeDateFormatting();

  if (AppConfig.hasSupabase) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
  }

  await configureDependencies();
  appTalker.info('Pro Gym started (${AppConfig.hasSupabase ? 'Supabase' : 'in-memory data'})');

  // Restores a saved session; the router shows a splash until it knows.
  final auth = sl<AuthCubit>();
  unawaited(auth.start());
  runApp(ProGymApp(router: createRouter(auth)));
}

/// Errors anywhere and every Cubit state change go to the log screen.
void _installLogging() {
  FlutterError.onError = (details) {
    appTalker.handle(details.exception, details.stack, 'Flutter error');
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    appTalker.handle(error, stack, 'Uncaught error');
    return true;
  };
  Bloc.observer = TalkerBlocObserver(
    talker: appTalker,
    // State objects can be large (lists of members): log the type only.
    settings: const TalkerBlocLoggerSettings(printStateFullData: false, printChanges: true),
  );
}
