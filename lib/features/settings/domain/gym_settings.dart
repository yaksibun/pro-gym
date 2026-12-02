import 'package:equatable/equatable.dart';

import '../../../core/result/result.dart';

/// Gym-wide switches the super admin controls.
class GymSettings extends Equatable {
  const GymSettings({this.firstVisitFree = true});

  /// A new member's first visit is free, once.
  final bool firstVisitFree;

  GymSettings copyWith({bool? firstVisitFree}) =>
      GymSettings(firstVisitFree: firstVisitFree ?? this.firstVisitFree);

  @override
  List<Object?> get props => [firstVisitFree];
}

abstract interface class GymSettingsRepository {
  Future<Result<GymSettings>> get();
  Future<Result<GymSettings>> save(GymSettings settings);
}

class GetGymSettings {
  const GetGymSettings(this._repository);

  final GymSettingsRepository _repository;

  Future<Result<GymSettings>> call() => _repository.get();
}

class SaveGymSettings {
  const SaveGymSettings(this._repository);

  final GymSettingsRepository _repository;

  Future<Result<GymSettings>> call(GymSettings settings) => _repository.save(settings);
}
