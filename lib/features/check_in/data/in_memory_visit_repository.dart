import 'dart:async';

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/time/date_x.dart';
import '../domain/entities/visit.dart';
import '../domain/repositories/visit_repository.dart';

class InMemoryVisitRepository implements VisitRepository {
  InMemoryVisitRepository([Iterable<Visit> seed = const []]) : _visits = [...seed];

  final List<Visit> _visits;
  final _changes = StreamController<void>.broadcast();
  int _sequence = 0;

  /// Newest first.
  List<Visit> _on(DateTime day, {String? memberId}) => _visits
      .where((v) => v.at.isSameDay(day) && (memberId == null || v.memberId == memberId))
      .toList()
    ..sort((a, b) => b.at.compareTo(a.at));

  @override
  Future<Result<List<Visit>>> visitsOn(DateTime day, {String? memberId}) async =>
      Ok(_on(day, memberId: memberId));

  List<Visit> get all => List.unmodifiable(_visits);

  @override
  Future<Result<List<Visit>>> recentForMember(String memberId, {int limit = 20}) async =>
      Ok((_visits.where((v) => v.memberId == memberId).toList()..sort((a, b) => b.at.compareTo(a.at)))
          .take(limit)
          .toList());

  @override
  Future<Result<List<Visit>>> since(DateTime from) async =>
      Ok(_visits.where((v) => !v.at.isBefore(from)).toList()..sort((a, b) => b.at.compareTo(a.at)));

  @override
  Stream<List<Visit>> watchVisitsOn(DateTime day) async* {
    yield _on(day);
    yield* _changes.stream.map((_) => _on(day));
  }

  @override
  Future<Result<Visit>> add({
    required VisitKind kind,
    required CheckInMethod method,
    required DateTime at,
    String? memberId,
    String? memberName,
    bool isRepeat = false,
    String? subscriptionId,
  }) async {
    final visit = Visit(
      id: 'visit-new-${++_sequence}',
      memberId: memberId,
      memberName: memberName,
      kind: kind,
      method: method,
      at: at,
      isRepeat: isRepeat,
      subscriptionId: subscriptionId,
    );
    _visits.add(visit);
    _changes.add(null);
    return Ok(visit);
  }

  @override
  Future<Result<Map<String, int>>> usedBySubscriptions(List<String> subscriptionIds) async => Ok({
        for (final id in subscriptionIds)
          id: _visits.where((v) => v.subscriptionId == id && !v.isRepeat).length,
      });

  @override
  Future<Result<void>> remove(String visitId) async {
    final before = _visits.length;
    _visits.removeWhere((v) => v.id == visitId);
    if (_visits.length == before) return Err(NotFoundFailure('visit $visitId'));
    _changes.add(null);
    return const Ok(null);
  }
}
