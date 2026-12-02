import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import 'scanner_camera_storage.dart';

/// Live camera preview with a scan frame. Reports every decoded QR value,
/// several times a second while a card is in view; de-duplication is the
/// caller's job (see `ScanGate`).
///
/// [screen] names the screen for the remembered front/back choice; the
/// camera button flips it.
class QrScannerView extends StatefulWidget {
  const QrScannerView({
    super.key,
    required this.onCode,
    required this.screen,
    this.cameraStorage,
    this.frontByDefault = false,
    this.hint,
    this.frameSize = 168,
  });

  final ValueChanged<String> onCode;
  final String screen;
  final ScannerCameraStorage? cameraStorage;
  final bool frontByDefault;
  final String? hint;
  final double frameSize;

  @override
  State<QrScannerView> createState() => _QrScannerViewState();
}

class _QrScannerViewState extends State<QrScannerView> {
  late bool _front = widget.cameraStorage?.usesFront(widget.screen) ?? widget.frontByDefault;
  late MobileScannerController? _controller = _newController();
  bool _switching = false;

  // `normal`, not `noDuplicates`: on Android `noDuplicates` never reports the
  // same card twice in a row, so a member whose first read was dropped (the
  // screen was busy) could hold their card up forever without a check-in.
  MobileScannerController _newController() => MobileScannerController(
        formats: const [BarcodeFormat.qrCode],
        facing: _front ? CameraFacing.front : CameraFacing.back,
      );

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _flipCamera() async {
    if (_switching) return;
    final old = _controller;
    setState(() {
      _switching = true;
      _controller = null;
    });
    // The camera must be released before the other one can start.
    await old?.dispose();
    if (!mounted) return;
    final front = !_front;
    setState(() {
      _front = front;
      _controller = _newController();
      _switching = false;
    });
    await widget.cameraStorage?.setUsesFront(widget.screen, front: front);
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        widget.onCode(value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.hint;
    final controller = _controller;
    final compact = widget.frameSize < 120;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: ColoredBox(
        color: AppColors.camera,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (controller != null)
              MobileScanner(
                key: ObjectKey(controller),
                controller: controller,
                onDetect: _onDetect,
                errorBuilder: (context, error) => _CameraUnavailable(compact: compact),
              ),
            IgnorePointer(
              child: Center(
                child: CustomPaint(
                  size: Size.square(widget.frameSize),
                  painter: const _ScanFramePainter(),
                ),
              ),
            ),
            if (hint != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFC9CDD6), fontSize: 14),
                ),
              ),
            Positioned(
              top: compact ? 4 : 8,
              right: compact ? 4 : 8,
              child: _FlipCameraButton(compact: compact, onPressed: _switching ? null : _flipCamera),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlipCameraButton extends StatelessWidget {
  const _FlipCameraButton({required this.compact, required this.onPressed});

  final bool compact;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 32.0 : 44.0;
    return Tooltip(
      message: context.l10n.switchCamera,
      child: Material(
        color: const Color(0x99000000),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Icon(Icons.cameraswitch_outlined, color: AppColors.onDark, size: compact ? 18 : 22),
          ),
        ),
      ),
    );
  }
}

class _CameraUnavailable extends StatelessWidget {
  const _CameraUnavailable({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return const Center(child: Icon(Icons.videocam_off_outlined, color: AppColors.onDarkMuted, size: 28));
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.videocam_off_outlined, color: AppColors.onDarkMuted, size: 32),
            const SizedBox(height: 8),
            Text(
              context.l10n.cameraUnavailable,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.onDarkMuted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  const _ScanFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final corner = Paint()
      ..color = AppColors.scanLine
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final len = size.width * 0.2;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, len)
      ..lineTo(0, 0)
      ..lineTo(len, 0)
      ..moveTo(w - len, 0)
      ..lineTo(w, 0)
      ..lineTo(w, len)
      ..moveTo(w, h - len)
      ..lineTo(w, h)
      ..lineTo(w - len, h)
      ..moveTo(len, h)
      ..lineTo(0, h)
      ..lineTo(0, h - len);
    canvas.drawPath(path, corner);

    final line = Paint()
      ..color = AppColors.scanLine
      ..strokeWidth = 2;
    canvas.drawLine(Offset(w * 0.08, h / 2), Offset(w * 0.92, h / 2), line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
