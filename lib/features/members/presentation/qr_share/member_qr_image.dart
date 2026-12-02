import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../domain/entities/member.dart';

/// The member's card as a PNG: logo band, QR code, name and ID.
/// Used for sharing from the app and, via Storage, by the Telegram bot.
Future<Uint8List> renderMemberQrPng(Member member) async {
  const width = 720.0;
  const height = 960.0;
  const qrSize = 520.0;
  const bandHeight = 150.0;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));

  canvas.drawRect(const Rect.fromLTWH(0, 0, width, height), Paint()..color = Colors.white);
  _drawLogoBand(canvas, width, bandHeight);

  final qr = QrPainter(
    data: member.code,
    version: QrVersions.auto,
    errorCorrectionLevel: QrErrorCorrectLevel.M,
    gapless: true,
    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
    dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
  );
  canvas
    ..save()
    ..translate((width - qrSize) / 2, bandHeight + 46);
  qr.paint(canvas, const Size.square(qrSize));
  canvas.restore();

  _centered(canvas, member.fullName, top: 752, fontSize: 40, color: AppColors.ink, weight: FontWeight.w700, width: width);
  final id = member.number > 0 ? '№ ${member.number}  ·  ID: ${member.code}' : 'ID: ${member.code}';
  _centered(canvas, id, top: 816, fontSize: 28, color: AppColors.muted, weight: FontWeight.w500, width: width);
  canvas.drawRect(const Rect.fromLTWH(0, height - 14, width, 14), Paint()..color = BrandColors.orange);

  final image = await recorder.endRecording().toImage(width.toInt(), height.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// Black band with the mark and "PRO GYM" ("PRO" on an orange block).
void _drawLogoBand(Canvas canvas, double width, double bandHeight) {
  canvas.drawRect(Rect.fromLTWH(0, 0, width, bandHeight), Paint()..color = BrandColors.black);

  const markHeight = 92.0;
  final markWidth = markHeight * brandMarkSize.width / brandMarkSize.height;
  const fontSize = 54.0;
  const blockPadding = 14.0;
  final pro = _paragraph('PRO', fontSize: fontSize, color: BrandColors.black, weight: FontWeight.w900);
  final gym = _paragraph('GYM', fontSize: fontSize, color: Colors.white, weight: FontWeight.w900);

  final total = markWidth + 26 + (pro.maxIntrinsicWidth + blockPadding * 2) + 14 + gym.maxIntrinsicWidth;
  var x = (width - total) / 2;
  final centerY = bandHeight / 2;

  paintBrandMark(canvas, Rect.fromLTWH(x, centerY - markHeight / 2, markWidth, markHeight), ink: Colors.white);
  x += markWidth + 26;

  final blockWidth = pro.maxIntrinsicWidth + blockPadding * 2;
  canvas.drawRect(Rect.fromLTWH(x, centerY - pro.height / 2 - 4, blockWidth, pro.height + 8), Paint()..color = BrandColors.orange);
  canvas.drawParagraph(pro, Offset(x + blockPadding, centerY - pro.height / 2));
  x += blockWidth + 14;

  canvas.drawParagraph(gym, Offset(x, centerY - gym.height / 2));
}

ui.Paragraph _paragraph(String text, {required double fontSize, required Color color, required FontWeight weight}) =>
    (ui.ParagraphBuilder(ui.ParagraphStyle(maxLines: 1))
          ..pushStyle(ui.TextStyle(color: color, fontSize: fontSize, fontWeight: weight))
          ..addText(text))
        .build()
      ..layout(const ui.ParagraphConstraints(width: double.infinity));

void _centered(
  Canvas canvas,
  String text, {
  required double top,
  required double fontSize,
  required Color color,
  required FontWeight weight,
  required double width,
}) {
  const sidePadding = 40.0;
  final paragraph = (ui.ParagraphBuilder(ui.ParagraphStyle(textAlign: TextAlign.center, maxLines: 1, ellipsis: '…'))
        ..pushStyle(ui.TextStyle(color: color, fontSize: fontSize, fontWeight: weight))
        ..addText(text))
      .build()
    ..layout(ui.ParagraphConstraints(width: width - sidePadding * 2));
  canvas.drawParagraph(paragraph, Offset(sidePadding, top));
}
