import 'package:equatable/equatable.dart';

import '../../../membership/domain/entities/plan.dart';
import '../../../membership/domain/entities/subscription.dart';
import '../../../schedule/domain/entities/work_schedule.dart';
import 'visit.dart';

/// The visit kind an entry on [plan] is recorded as.
VisitKind visitKindOf(Plan? plan) => switch (plan?.type) {
      PlanType.vip => VisitKind.vip,
      PlanType.monthly => VisitKind.monthly,
      PlanType.daily || null => VisitKind.daily,
    };

/// What the gym's rules say about letting a member in right now.
sealed class AccessDecision extends Equatable {
  const AccessDecision();

  /// `true` when the entry can be recorded without an admin decision.
  bool get grantsEntry => false;

  /// The kind of visit recorded if the member is admitted.
  VisitKind get visitKind => VisitKind.daily;

  /// The subscription an admitted entry uses (and, for a monthly plan, counts against).
  String? get subscriptionId => null;

  /// `true` when an admin may let the member in anyway, without payment.
  /// Decisions that require a payment are never overridable.
  bool get adminCanOverride => false;

  @override
  List<Object?> get props => [];
}

/// A running monthly or VIP subscription lets the member in.
final class SubscriptionActive extends AccessDecision {
  const SubscriptionActive({
    required this.subscription,
    required this.plan,
    required this.daysLeft,
    required this.coveredUntil,
    this.visitsLeft,
  });

  final Subscription subscription;
  final Plan plan;
  final int daysLeft;

  /// Last paid day, following renewals.
  final DateTime coveredUntil;

  /// Entries left after this one (monthly); `null` = unlimited (VIP).
  final int? visitsLeft;

  @override
  bool get grantsEntry => true;

  @override
  VisitKind get visitKind => visitKindOf(plan);

  @override
  String? get subscriptionId => subscription.id;

  @override
  List<Object?> get props => [subscription, plan, daysLeft, coveredUntil, visitsLeft];
}

/// Still valid, but few days or entries are left.
final class SubscriptionExpiring extends AccessDecision {
  const SubscriptionExpiring({
    required this.subscription,
    required this.plan,
    required this.daysLeft,
    required this.coveredUntil,
    required this.renewalPrice,
    this.visitsLeft,
  });

  final Subscription subscription;
  final Plan plan;
  final int daysLeft;
  final DateTime coveredUntil;
  final int? visitsLeft;

  /// Price of the next period of the same plan, to offer renewal right away.
  final int renewalPrice;

  @override
  bool get grantsEntry => true;

  @override
  VisitKind get visitKind => visitKindOf(plan);

  @override
  String? get subscriptionId => subscription.id;

  @override
  List<Object?> get props => [subscription, plan, daysLeft, coveredUntil, visitsLeft, renewalPrice];
}

/// The subscription's dates have run out.
final class SubscriptionExpired extends AccessDecision {
  const SubscriptionExpired({required this.endedOn, required this.plan, required this.prices});

  final DateTime endedOn;
  final Plan plan;

  /// What renewal, a daily pass or another plan costs this member.
  final PriceOffer prices;

  @override
  List<Object?> get props => [endedOn, plan, prices];
}

/// A monthly plan's entries are all used, before its dates ran out.
final class VisitsUsedUp extends AccessDecision {
  const VisitsUsedUp({
    required this.subscription,
    required this.plan,
    required this.coveredUntil,
    required this.prices,
  });

  final Subscription subscription;
  final Plan plan;
  final DateTime coveredUntil;
  final PriceOffer prices;

  int get limit => plan.visitsPerPeriod ?? 0;

  @override
  List<Object?> get props => [subscription, plan, coveredUntil, prices];
}

/// No subscription: pays per visit, buys a plan, or (first time) comes free.
final class DailyPassRequired extends AccessDecision {
  const DailyPassRequired({required this.prices, this.firstVisitFree = false});

  final PriceOffer prices;

  /// Never visited and the gym gives the first visit free.
  final bool firstVisitFree;

  int get price => prices.daily;

  @override
  List<Object?> get props => [prices, firstVisitFree];
}

/// Already used today's entry.
final class AlreadyCheckedIn extends AccessDecision {
  const AlreadyCheckedIn({required this.firstVisitAt, this.daysLeft, this.plan});

  final DateTime firstVisitAt;

  /// Days left on the subscription; `null` for a daily visitor.
  final int? daysLeft;

  /// The running subscription's plan; `null` for a daily visitor.
  final Plan? plan;

  @override
  VisitKind get visitKind => visitKindOf(plan);

  @override
  bool get adminCanOverride => true;

  @override
  List<Object?> get props => [firstVisitAt, daysLeft, plan];
}

/// The member's plan does not cover today's weekday.
final class DayNotAllowed extends AccessDecision {
  const DayNotAllowed({required this.subscription, required this.plan, required this.prices});

  final Subscription subscription;
  final Plan plan;
  final PriceOffer prices;

  @override
  VisitKind get visitKind => visitKindOf(plan);

  @override
  String? get subscriptionId => subscription.id;

  @override
  bool get adminCanOverride => true;

  @override
  List<Object?> get props => [subscription, plan, prices];
}

final class GymClosed extends AccessDecision {
  const GymClosed({this.todayHours, this.subscription, this.plan});

  /// `null` when the gym does not open at all today.
  final OpeningHours? todayHours;

  /// The usable subscription, if the member has one.
  final Subscription? subscription;
  final Plan? plan;

  bool get hasSubscription => subscription != null;

  @override
  VisitKind get visitKind => visitKindOf(plan);

  @override
  String? get subscriptionId => subscription?.id;

  /// A subscriber may be let in outside hours; a daily visitor must still pay.
  @override
  bool get adminCanOverride => hasSubscription;

  @override
  List<Object?> get props => [todayHours, subscription, plan];
}
