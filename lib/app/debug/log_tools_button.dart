import 'package:flutter/material.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../core/logging/app_talker.dart';

/// Hidden log tools, as in Eshikchi mobile: long-press anywhere to show a
/// draggable bug button; tap it to open the Talker log screen.
class LogToolsOverlay extends StatefulWidget {
  const LogToolsOverlay({super.key, required this.navigatorKey, required this.child, this.isAllowed});

  /// The app's root navigator (this overlay sits above it).
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  /// Checked on long-press; `false` keeps the logs closed (the member-facing kiosk).
  final bool Function()? isAllowed;

  @override
  State<LogToolsOverlay> createState() => _LogToolsOverlayState();
}

class _LogToolsOverlayState extends State<LogToolsOverlay> {
  static const _buttonSize = 56.0;

  bool _visible = false;
  Offset? _position;

  void _openLogs() {
    widget.navigatorKey.currentState?.push(
      MaterialPageRoute<void>(builder: (_) => TalkerScreen(talker: appTalker)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: () {
        if (widget.isAllowed?.call() ?? true) setState(() => _visible = !_visible);
      },
      child: Stack(
        children: [
          widget.child,
          if (_visible && (widget.isAllowed?.call() ?? true))
            Builder(
              builder: (context) {
                final size = MediaQuery.sizeOf(context);
                final position = _position ??= Offset(size.width - 72, size.height - 160);
                Offset clampToScreen(Offset o) => Offset(
                      o.dx.clamp(0, size.width - _buttonSize),
                      o.dy.clamp(0, size.height - _buttonSize),
                    );
                final at = clampToScreen(position);
                return Positioned(
                  left: at.dx,
                  top: at.dy,
                  child: GestureDetector(
                    onPanUpdate: (d) => setState(() => _position = clampToScreen(at + d.delta)),
                    // No FloatingActionButton/Tooltip here: this sits above the
                    // Navigator, so there is no Overlay for a tooltip to use.
                    child: Semantics(
                      button: true,
                      label: 'Logs',
                      child: Material(
                        color: Theme.of(context).colorScheme.primary,
                        shape: const CircleBorder(),
                        elevation: 6,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _openLogs,
                          child: SizedBox.square(
                            dimension: _buttonSize,
                            child: Icon(Icons.bug_report, color: Theme.of(context).colorScheme.onPrimary),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
