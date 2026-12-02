import '../../../core/time/app_clock.dart';

/// Decides which camera reads become check-ins.
///
/// The camera reports a card several times a second while it is in view.
/// The card handled last is ignored until it has been out of view for
/// [rearmAfter], so a member who keeps holding their phone up is not checked
/// in twice. Any other card passes at once, even one that showed up while
/// the screen was busy: it is still in view when the screen is free again.
class ScanGate {
  ScanGate(this._clock, {this.rearmAfter = const Duration(seconds: 3)});

  final AppClock _clock;
  final Duration rearmAfter;

  String? _handledCode;
  DateTime? _handledSeenAt;

  /// `false` while [code] is the card just handled and is still in view.
  /// Call for every read, even when the screen is busy, so a card that never
  /// leaves the camera stays ignored.
  bool isFresh(String code) {
    final seenAt = _handledSeenAt;
    if (code != _handledCode || seenAt == null) return true;
    final now = _clock.now();
    _handledSeenAt = now;
    return now.difference(seenAt) >= rearmAfter;
  }

  /// Marks [code] as handled now.
  void handled(String code) {
    _handledCode = code;
    _handledSeenAt = _clock.now();
  }
}
