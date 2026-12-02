import '../../../../core/result/result.dart';
import '../entities/visit.dart';
import '../repositories/visit_repository.dart';

/// Undo an entry recorded by mistake.
class CancelVisit {
  const CancelVisit(this._visits);

  final VisitRepository _visits;

  Future<Result<void>> call(String visitId) => _visits.remove(visitId);
}

/// Live list of one day's entries for the reception panel.
class WatchVisitsOn {
  const WatchVisitsOn(this._visits);

  final VisitRepository _visits;

  Stream<List<Visit>> call(DateTime day) => _visits.watchVisitsOn(day);
}
