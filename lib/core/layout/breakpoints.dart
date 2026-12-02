import 'package:flutter/widgets.dart';

/// Phone, tablet (reception) and desktop layouts.
enum ScreenSize {
  compact,
  medium,
  expanded;

  static ScreenSize fromWidth(double width) {
    if (width < 600) return ScreenSize.compact;
    if (width < 1100) return ScreenSize.medium;
    return ScreenSize.expanded;
  }
}

extension ScreenSizeX on BuildContext {
  ScreenSize get screenSize => ScreenSize.fromWidth(MediaQuery.sizeOf(this).width);
}
