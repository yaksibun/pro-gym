import 'package:equatable/equatable.dart';

import '../../../members/domain/entities/member.dart';

enum PlanType { daily, monthly, vip }

/// A tariff the gym sells. Prices are whole so'm, one for men and one for
/// women.
class Plan extends Equatable {
  const Plan({
    required this.id,
    required this.type,
    required this.priceMale,
    int? priceFemale,
    this.durationDays,
    this.visitsPerDay = 1,
    this.visitsPerPeriod,
    this.allowedWeekdays = const {1, 2, 3, 4, 5, 6, 7},
  }) : priceFemale = priceFemale ?? priceMale;

  final String id;
  final PlanType type;
  final int priceMale;
  final int priceFemale;

  /// Length of a subscription in days (monthly and VIP).
  final int? durationDays;

  /// How many entries count per day; `null` means unlimited.
  final int? visitsPerDay;

  /// Entries one subscription gives over its whole period (monthly: 13);
  /// `null` means unlimited (VIP).
  final int? visitsPerPeriod;

  /// [DateTime.monday] .. [DateTime.sunday].
  final Set<int> allowedWeekdays;

  bool get isSubscription => type != PlanType.daily;

  bool allows(DateTime day) => allowedWeekdays.contains(day.weekday);

  /// Price for a member; men's price when the gender is not known.
  int priceFor(Gender? gender) => gender == Gender.female ? priceFemale : priceMale;

  Plan copyWith({
    int? priceMale,
    int? priceFemale,
    int? durationDays,
    int? visitsPerDay,
    bool unlimitedVisits = false,
    int? visitsPerPeriod,
    Set<int>? allowedWeekdays,
  }) =>
      Plan(
        id: id,
        type: type,
        priceMale: priceMale ?? this.priceMale,
        priceFemale: priceFemale ?? this.priceFemale,
        durationDays: durationDays ?? this.durationDays,
        visitsPerDay: unlimitedVisits ? null : (visitsPerDay ?? this.visitsPerDay),
        visitsPerPeriod: visitsPerPeriod ?? this.visitsPerPeriod,
        allowedWeekdays: allowedWeekdays ?? this.allowedWeekdays,
      );

  @override
  List<Object?> get props =>
      [id, type, priceMale, priceFemale, durationDays, visitsPerDay, visitsPerPeriod, allowedWeekdays];
}

/// What each plan costs one particular member.
class PriceOffer extends Equatable {
  const PriceOffer({
    required this.daily,
    required this.monthly,
    required this.vip,
    this.available = const {PlanType.daily, PlanType.monthly, PlanType.vip},
  });

  final int daily;
  final int monthly;
  final int vip;

  /// Plans the gym sells; a plan removed from `plans` is never offered.
  final Set<PlanType> available;

  bool sells(PlanType type) => available.contains(type);

  int of(PlanType type) => switch (type) {
        PlanType.daily => daily,
        PlanType.monthly => monthly,
        PlanType.vip => vip,
      };

  @override
  List<Object?> get props => [daily, monthly, vip, available];
}
