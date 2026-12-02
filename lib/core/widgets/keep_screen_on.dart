import 'package:flutter/widgets.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../logging/app_talker.dart';

/// Keeps the display awake while [child] is shown: a check-in tablet that
/// dims and locks also stops its camera.
class KeepScreenOn extends StatefulWidget {
  const KeepScreenOn({super.key, required this.child});

  final Widget child;

  @override
  State<KeepScreenOn> createState() => _KeepScreenOnState();
}

class _KeepScreenOnState extends State<KeepScreenOn> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _set(on: true);
    // Browsers drop the lock when the tab is hidden; take it again.
    _lifecycle = AppLifecycleListener(onResume: () => _set(on: true));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _set(on: false);
    super.dispose();
  }

  Future<void> _set({required bool on}) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (e, stack) {
      // Not every browser allows it; the screen then follows its own timeout.
      appTalker.handle(e, stack, 'Wake lock unavailable');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
