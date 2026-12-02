import 'package:flutter/widgets.dart';

/// Closes the on-screen keyboard when the user taps outside a text field
/// or starts scrolling. iOS does neither by itself, and its number pad has
/// no "Done" key. Taps on buttons and fields still reach them: the inner
/// widget wins the gesture.
class KeyboardDismisser extends StatelessWidget {
  const KeyboardDismisser({super.key, required this.child});

  final Widget child;

  static void _dismiss() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollStartNotification>(
      // Only a finger drag; the automatic scroll that reveals a focused
      // field has no drag details and must not close the keyboard.
      onNotification: (n) {
        if (n.dragDetails != null) _dismiss();
        return false;
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _dismiss,
        child: child,
      ),
    );
  }
}
