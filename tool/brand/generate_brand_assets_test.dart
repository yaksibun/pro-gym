// Renders the app icon PNGs from the same drawing code the app uses.
//   flutter test tool/brand/generate_brand_assets_test.dart
// then: dart run flutter_launcher_icons
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/widgets/brand_logo.dart';

Future<void> _writePng(String path, double size, void Function(Canvas canvas, Size size) draw) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  draw(canvas, Size.square(size));
  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('generate brand assets', (tester) async {
    await tester.runAsync(() async {
      // iOS / web / Windows: no transparency, white tile.
      await _writePng('assets/brand/app_icon.png', 1024, (canvas, size) {
        canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
        paintBrandMark(canvas, Rect.fromCenter(center: size.center(Offset.zero), width: 950, height: 950));
      });
      // Android adaptive icon: transparent foreground inside the 66% safe zone.
      await _writePng('assets/brand/app_icon_foreground.png', 1024, (canvas, size) {
        paintBrandMark(canvas, Rect.fromCenter(center: size.center(Offset.zero), width: 620, height: 620));
      });
    });
    expect(File('assets/brand/app_icon.png').existsSync(), isTrue);
  });
}
