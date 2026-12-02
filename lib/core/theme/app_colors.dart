import 'package:flutter/material.dart';

/// Colour tokens from the approved design canvas.
abstract final class AppColors {
  // Neutrals (slightly blue-biased greys).
  static const ink = Color(0xFF14161B);
  static const ground = Color(0xFFF2F3F5);
  static const surface = Color(0xFFFFFFFF);
  static const subtle = Color(0xFFF7F8FA);
  static const line = Color(0xFFDFE2E8);
  static const lineSoft = Color(0xFFECEEF2);
  static const lineStrong = Color(0xFFC9CDD6);
  static const muted = Color(0xFF5A6070);

  // Dark surfaces (sidebar, kiosk, camera).
  static const dark1 = Color(0xFF1C1E24);
  static const dark2 = Color(0xFF22252C);
  static const camera = Color(0xFF1A1C22);
  static const onDark = Color(0xFFF2F3F5);
  static const onDarkMuted = Color(0xFFA3A8B4);

  // Accent (cobalt).
  static const accent = Color(0xFF2B4EE6);
  static const accentPressed = Color(0xFF1E3BB8);
  static const accentSoft = Color(0xFFE8EDFF);
  static const accentText = Color(0xFF2440C4);
  static const scanLine = Color(0xFF6E8BFF);
}

/// Semantic state colours. Always shown together with an icon and a label,
/// never as colour alone.
enum StatusTone {
  success(fg: Color(0xFF14703A), bg: Color(0xFFE3F4E8), strong: Color(0xFF0F4F29), bar: Color(0xFF14703A)),
  warning(fg: Color(0xFF8F4A00), bg: Color(0xFFFDF0DC), strong: Color(0xFF5E3100), bar: Color(0xFFB76A00)),
  danger(fg: Color(0xFFA8200D), bg: Color(0xFFFDE7E4), strong: Color(0xFF6E1408), bar: Color(0xFFA8200D)),
  info(fg: Color(0xFF2440C4), bg: Color(0xFFE8EDFF), strong: Color(0xFF172C8F), bar: Color(0xFF2B4EE6)),
  neutral(fg: Color(0xFF474C57), bg: Color(0xFFECEDF0), strong: Color(0xFF22252C), bar: Color(0xFF5A6070));

  const StatusTone({required this.fg, required this.bg, required this.strong, required this.bar});

  final Color fg;
  final Color bg;
  final Color strong;
  final Color bar;
}
