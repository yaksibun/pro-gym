import '../../../../core/result/result.dart';
import '../entities/visit.dart';

abstract interface class VisitRepository {
  Future<Result<List<Visit>>> visitsOn(DateTime day, {String? memberId});

  /// A member's latest visits, newest first.
  Future<Result<List<Visit>>> recentForMember(String memberId, {int limit = 20});

  /// Every visit from [from] (inclusive) to now, for reports.
  Future<Result<List<Visit>>> since(DateTime from);

  /// Emits the day's visits now and again after every change.
  Stream<List<Visit>> watchVisitsOn(DateTime day);

  Future<Result<Visit>> add({
    required VisitKind kind,
    required CheckInMethod method,
    required DateTime at,
    String? memberId,
    String? memberName,
    bool isRepeat = false,
    String? subscriptionId,
  });

  /// Counted (non-repeat) entries on each of [subscriptionIds].
  Future<Result<Map<String, int>>> usedBySubscriptions(List<String> subscriptionIds);

  Future<Result<void>> remove(String visitId);
}
