import 'package:equatable/equatable.dart';

/// How the member was identified at the door.
enum CheckInMethod { qrScan, search, kiosk, gymQr }

enum VisitKind {
  vip,
  monthly,
  daily,

  /// The free first visit.
  trial;

  /// Entry on a monthly or VIP subscription.
  bool get isSubscription => this == vip || this == monthly;
}

class Visit extends Equatable {
  const Visit({
    required this.id,
    required this.kind,
    required this.method,
    required this.at,
    this.memberId,
    this.memberName,
    this.isRepeat = false,
    this.subscriptionId,
  });

  final String id;

  /// `null` for an anonymous daily visitor.
  final String? memberId;

  /// Name snapshot for lists; `null` when the visitor gave no name.
  final String? memberName;
  final VisitKind kind;
  final CheckInMethod method;
  final DateTime at;

  /// A second entry on the same day (the member stepped out and came back).
  /// Repeats are logged but not counted as new visits.
  final bool isRepeat;

  /// The subscription this entry used (counts a monthly plan's entries).
  final String? subscriptionId;

  @override
  List<Object?> get props => [id, memberId, memberName, kind, method, at, isRepeat, subscriptionId];
}
