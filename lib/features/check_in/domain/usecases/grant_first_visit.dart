import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/time/app_clock.dart';
import '../../../members/domain/entities/member.dart';
import '../../../settings/domain/gym_settings.dart';
import '../entities/visit.dart';
import '../repositories/visit_repository.dart';

/// The free first visit: once per member, only before any other visit, and
/// only while the gym offers it. The database allows one per member too.
class GrantFirstVisit {
  const GrantFirstVisit({required this._visits, required this._settings, required this._clock});

  final VisitRepository _visits;
  final GymSettingsRepository _settings;
  final AppClock _clock;

  Future<Result<Visit>> call(Member member, {required CheckInMethod method}) async {
    final (settings, recent) = await (_settings.get(), _visits.recentForMember(member.id, limit: 1)).wait;
    if (settings case Err(:final failure)) return Err(failure);
    if (recent case Err(:final failure)) return Err(failure);
    if (!settings.valueOrNull!.firstVisitFree || recent.valueOrNull!.isNotEmpty) {
      return const Err(ValidationFailure(ValidationReason.firstVisitUsed));
    }
    return _visits.add(
      kind: VisitKind.trial,
      method: method,
      at: _clock.now(),
      memberId: member.id,
      memberName: member.fullName,
    );
  }
}
