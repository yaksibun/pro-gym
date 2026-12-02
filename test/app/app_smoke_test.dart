import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pro_gym/app/app.dart';
import 'package:pro_gym/app/auth/auth_cubit.dart';
import 'package:pro_gym/app/di/injection.dart';
import 'package:pro_gym/app/router/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens every screen at phone, tablet and desktop sizes (in-memory data,
/// local owner) and fails on any layout or build error.
void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting();
    await configureDependencies();
  });

  const sizes = {
    'phone': Size(390, 844),
    'tablet': Size(1024, 768),
    'desktop': Size(1440, 900),
  };

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('every tab renders on $name', (tester) async {
      // Fonts are not bundled in tests; their load errors are not layout errors.
      final errors = <FlutterErrorDetails>[];
      final original = FlutterError.onError;
      FlutterError.onError = (d) {
        if (!d.exceptionAsString().contains('GoogleFonts')) errors.add(d);
      };
      addTearDown(() => FlutterError.onError = original);

      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final auth = sl<AuthCubit>();
      await auth.start();
      final router = createRouter(auth);
      await tester.pumpWidget(ProGymApp(router: router));
      // Fixed frames, not pumpAndSettle: spinners and the camera never settle.
      Future<void> frames() async {
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await frames();
      final problems = <String>[];
      for (final route in ['/check-in', '/members', '/dashboard', '/settings', '/admins', '/kiosk']) {
        router.go(route);
        await frames();
        for (final e in errors) {
          // The full report names the widget and its source line.
          final culprit = e.toString().split('\n').where((line) => line.contains('file:///')).take(1).join();
          problems.add('$route on $name: ${e.exceptionAsString().split('\n').first} ${culprit.trim()}');
        }
        errors.clear();
      }
      // Leave nothing running after the test.
      await tester.pumpWidget(const SizedBox());
      await frames();
      FlutterError.onError = original;
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}
