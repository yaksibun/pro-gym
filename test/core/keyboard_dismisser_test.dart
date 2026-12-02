import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/widgets/keyboard_dismisser.dart';

void main() {
  Future<FocusNode> pumpField(WidgetTester tester, {VoidCallback? onButton}) async {
    final focus = FocusNode();
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => KeyboardDismisser(child: child!),
      home: Scaffold(
        body: ListView(
          children: [
            TextField(focusNode: focus),
            ElevatedButton(onPressed: onButton ?? () {}, child: const Text('Button')),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    ));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
    return focus;
  }

  testWidgets('tapping empty space closes the keyboard', (tester) async {
    final focus = await pumpField(tester);
    await tester.tapAt(const Offset(400, 500));
    await tester.pump();
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('scrolling closes the keyboard', (tester) async {
    final focus = await pumpField(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('buttons still work while the keyboard is open', (tester) async {
    var pressed = false;
    await pumpField(tester, onButton: () => pressed = true);
    await tester.tap(find.text('Button'));
    await tester.pump();
    expect(pressed, isTrue);
  });
}
