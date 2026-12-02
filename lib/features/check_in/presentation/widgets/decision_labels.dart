import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../membership/domain/entities/plan.dart';
import '../../domain/entities/access_decision.dart';
import '../../domain/entities/visit.dart';

extension CheckInMethodLabel on CheckInMethod {
  String label(AppLocalizations l) => switch (this) {
        CheckInMethod.qrScan => l.methodQr,
        CheckInMethod.search => l.methodSearch,
        CheckInMethod.kiosk => l.methodKiosk,
        CheckInMethod.gymQr => l.methodGymQr,
      };
}

extension VisitKindLabel on VisitKind {
  String label(AppLocalizations l) => switch (this) {
        VisitKind.vip => l.kindVip,
        VisitKind.monthly => l.kindMonthly,
        VisitKind.daily => l.kindDaily,
        VisitKind.trial => l.kindTrial,
      };
}

extension PlanTypeLabel on PlanType {
  String label(AppLocalizations l) => switch (this) {
        PlanType.daily => l.planDaily,
        PlanType.monthly => l.planMonthly,
        PlanType.vip => l.kindVip,
      };
}

/// "VIP · 23 kun qoldi" or "Oylik · 7 ta kirish" (left before this entry).
String _left(AppLocalizations l, Plan plan, int daysLeft, int? visitsLeft) => visitsLeft == null
    ? l.chipPlanLeft(plan.type.label(l), l.daysLeft(daysLeft))
    : l.chipPlanLeft(plan.type.label(l), l.visitsLeftShort(visitsLeft + 1));

/// Short status for a member row: "VIP · 23 kun qoldi", "VIP tugagan"...
extension AccessDecisionChip on AccessDecision {
  ({String label, StatusTone tone}) chip(AppLocalizations l) => switch (this) {
        SubscriptionActive(:final plan, :final daysLeft, :final visitsLeft) =>
          (label: _left(l, plan, daysLeft, visitsLeft), tone: StatusTone.success),
        SubscriptionExpiring(:final plan, :final daysLeft, :final visitsLeft) =>
          (label: _left(l, plan, daysLeft, visitsLeft), tone: StatusTone.warning),
        SubscriptionExpired(:final plan) => (label: l.resultPlanExpired(plan.type.label(l)), tone: StatusTone.danger),
        VisitsUsedUp() => (label: l.chipVisitsUsedUp, tone: StatusTone.danger),
        DailyPassRequired(:final firstVisitFree) =>
          (label: firstVisitFree ? l.resultTrial : l.chipDaily, tone: StatusTone.info),
        AlreadyCheckedIn() => (label: l.chipCheckedIn, tone: StatusTone.neutral),
        GymClosed() => (label: l.chipClosed, tone: StatusTone.neutral),
        DayNotAllowed() => (label: l.chipDayNotAllowed, tone: StatusTone.warning),
      };

  /// Label of the row button that opens the check-in.
  String rowAction(AppLocalizations l) => switch (this) {
        SubscriptionActive() || SubscriptionExpiring() => l.actionArrived,
        DailyPassRequired() => l.actionPay,
        _ => l.actionView,
      };
}

IconData toneIcon(StatusTone tone) => switch (tone) {
      StatusTone.success => Icons.check_rounded,
      StatusTone.warning => Icons.schedule_rounded,
      StatusTone.danger => Icons.close_rounded,
      StatusTone.info => Icons.payments_outlined,
      StatusTone.neutral => Icons.info_outline_rounded,
    };
