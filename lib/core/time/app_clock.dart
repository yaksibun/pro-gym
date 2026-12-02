import 'gym_time.dart';

/// Source of "now". Injected everywhere instead of calling
/// [DateTime.now] directly, so business rules can be tested at any date.
abstract interface class AppClock {
  /// The gym's wall time (see [GymTime]).
  DateTime now();
}

final class SystemClock implements AppClock {
  const SystemClock();

  @override
  DateTime now() => GymTime.now();
}
