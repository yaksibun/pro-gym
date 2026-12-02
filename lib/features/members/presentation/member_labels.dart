import '../../../core/format/formatters.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/date_x.dart';
import '../../../l10n/app_localizations.dart';
import '../../payments/domain/entities/payment.dart';
import '../domain/entities/member_overview.dart';

extension MemberStatusLabel on MemberStatus {
  ({String label, StatusTone tone}) chip(AppLocalizations l) => switch (kind) {
        MemberStatusKind.vipActive => (label: l.statusActive, tone: StatusTone.success),
        MemberStatusKind.vipExpiring => (label: l.daysLeft(daysLeft ?? 0), tone: StatusTone.warning),
        MemberStatusKind.vipExpired => (label: l.statusExpired, tone: StatusTone.danger),
        MemberStatusKind.daily => (label: l.statusDaily, tone: StatusTone.info),
      };
}

/// "Bugun, 14:02" / "Kecha, 19:20" / "27-noyabr".
String lastVisitLabel(AppLocalizations l, DateTime? at, DateTime today, String languageCode) {
  if (at == null) return l.neverVisited;
  final days = at.dateOnly.daysUntil(today);
  if (days == 0) return l.todayAt(Formatters.time(at));
  if (days == 1) return l.yesterdayAt(Formatters.time(at));
  return Formatters.dayMonth(at, languageCode);
}

String paymentPurposeLabel(AppLocalizations l, PaymentPurpose purpose) => switch (purpose) {
      PaymentPurpose.dailyPass => l.purposeDailyPass,
      PaymentPurpose.vipNew => l.purposeVipNew,
      PaymentPurpose.vipRenewal => l.purposeVipRenewal,
      PaymentPurpose.monthlyNew => l.purposeMonthlyNew,
      PaymentPurpose.monthlyRenewal => l.purposeMonthlyRenewal,
    };

String paymentMethodLabel(AppLocalizations l, PaymentMethod method) => switch (method) {
      PaymentMethod.cash => l.payCash,
      PaymentMethod.card => l.payCard,
      PaymentMethod.click => l.payClick,
      PaymentMethod.payme => l.payPayme,
    };
