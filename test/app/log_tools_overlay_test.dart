import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/app/debug/log_tools_button.dart';

void main() {
  testWidgets('long-press shows the bug button above the navigator without errors', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigatorKey,
      builder: (context, child) => LogToolsOverlay(navigatorKey: navigatorKey, child: child!),
      home: const Scaffold(body: SizedBox.expand()),
    ));

    await tester.longPressAt(const Offset(200, 200));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.bug_report), findsOneWidget);
  });

  testWidgets('the kiosk keeps the logs closed', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigatorKey,
      builder: (context, child) => LogToolsOverlay(navigatorKey: navigatorKey, isAllowed: () => false, child: child!),
      home: const Scaffold(body: SizedBox.expand()),
    ));

    await tester.longPressAt(const Offset(200, 200));
    await tester.pump();

    expect(find.byIcon(Icons.bug_report), findsNothing);
  });
}
