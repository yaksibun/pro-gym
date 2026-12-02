import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pro Gym brand colours (from the gym's logo).
abstract final class BrandColors {
  static const black = Color(0xFF111111);
  static const orange = Color(0xFFEF7A2E);
}

/// The mark in its own units: a kettlebell on a dumbbell bar with the
/// orange "P" emblem. [paintBrandMark] scales it into any rectangle.
const brandMarkSize = Size(760, 430);

/// Draws the mark centred in [target], keeping its proportions.
/// [ink] is the kettlebell and plates; use white on dark backgrounds.
void paintBrandMark(Canvas canvas, Rect target, {Color ink = BrandColors.black, Color accent = BrandColors.orange}) {
  final scale = math.min(target.width / brandMarkSize.width, target.height / brandMarkSize.height);
  canvas
    ..save()
    ..translate(
      target.center.dx - brandMarkSize.width * scale / 2,
      target.center.dy - brandMarkSize.height * scale / 2,
    )
    ..scale(scale);
  _paintMark(canvas, ink, accent);
  canvas.restore();
}

void _paintMark(Canvas canvas, Color ink, Color accent) {
  const cx = 380.0;
  const cy = 260.0;
  final fill = Paint()..color = ink;

  // Bar through the whole dumbbell.
  canvas.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTRB(30, cy - 19, 730, cy + 19), const Radius.circular(8)),
    fill,
  );

  // Plates, mirrored on both sides; the gaps between them are left empty.
  const plates = [
    (left: 150.0, right: 205.0, half: 150.0, radius: 26.0),
    (left: 99.0, right: 144.0, half: 110.0, radius: 20.0),
    (left: 60.0, right: 93.0, half: 75.0, radius: 15.0),
  ];
  for (final p in plates) {
    for (final mirrored in [false, true]) {
      final l = mirrored ? brandMarkSize.width - p.right : p.left;
      final r = mirrored ? brandMarkSize.width - p.left : p.right;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(l, cy - p.half, r, cy + p.half), Radius.circular(p.radius)),
        fill,
      );
    }
  }

  // Kettlebell handle: a thick ring whose lower half disappears into the body.
  canvas.drawCircle(
    const Offset(cx, 125),
    88,
    Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 46,
  );
  // Kettlebell body.
  canvas.drawCircle(const Offset(cx, cy), 150, fill);

  // Orange emblem: a tilted oval ring and a slanted "P".
  const emblem = Offset(cx, cy + 15);
  canvas
    ..save()
    ..translate(emblem.dx, emblem.dy)
    ..rotate(-0.21)
    ..drawOval(
      Rect.fromCenter(center: Offset.zero, width: 216, height: 124),
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15,
    )
    ..restore();

  final stem = Path()..addRect(const Rect.fromLTRB(-50, -64, -14, 64));
  final bowl = Path()
    ..addRRect(RRect.fromRectAndCorners(
      const Rect.fromLTRB(-50, -64, 54, 18),
      topRight: const Radius.circular(42),
      bottomRight: const Radius.circular(42),
    ));
  final hole = Path()
    ..addRRect(RRect.fromRectAndCorners(
      const Rect.fromLTRB(-14, -38, 22, -8),
      topRight: const Radius.circular(15),
      bottomRight: const Radius.circular(15),
    ));
  final letter = Path.combine(PathOperation.difference, Path.combine(PathOperation.union, stem, bowl), hole);
  canvas
    ..save()
    ..translate(emblem.dx, emblem.dy)
    ..transform(Matrix4.skewX(-0.24).storage)
    ..drawPath(letter, Paint()..color = accent)
    ..restore();
}

/// The mark as a widget, [height] tall.
class BrandMarkIcon extends StatelessWidget {
  const BrandMarkIcon({super.key, this.height = 32, this.ink = BrandColors.black});

  final double height;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final width = height * brandMarkSize.width / brandMarkSize.height;
    return CustomPaint(size: Size(width, height), painter: _MarkPainter(ink));
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) => paintBrandMark(canvas, Offset.zero & size, ink: ink);

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => oldDelegate.ink != ink;
}

/// Mark + "PRO GYM" wordmark ("PRO" on an orange block, like the sign).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.onDark = true, this.height = 30});

  final bool onDark;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ink = onDark ? Colors.white : BrandColors.black;
    final word = GoogleFonts.alfaSlabOne(fontSize: height * 0.62, height: 1.1, letterSpacing: 0.5);
    return Semantics(
      label: 'Pro Gym',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrandMarkIcon(height: height, ink: ink),
          SizedBox(width: height * 0.3),
          Container(
            color: BrandColors.orange,
            padding: EdgeInsets.symmetric(horizontal: height * 0.18),
            child: Text('PRO', style: word.copyWith(color: BrandColors.black)),
          ),
          SizedBox(width: height * 0.2),
          Text('GYM', style: word.copyWith(color: ink)),
        ],
      ),
    );
  }
}
