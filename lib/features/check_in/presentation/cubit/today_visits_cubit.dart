import 'dart:async';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/time/app_clock.dart';
import '../../../../core/time/date_x.dart';
import '../../domain/entities/visit.dart';
import '../../domain/usecases/visit_usecases.dart';

class TodayVisitsState extends Equatable {
  const TodayVisitsState({this.visits = const [], this.loaded = false});

  /// Newest first, repeats included (they are labelled in the list).
  final List<Visit> visits;
  final bool loaded;

  Iterable<Visit> get _counted => visits.where((v) => !v.isRepeat);

  int get total => _counted.length;
  /// Monthly and VIP entries.
  int get subscribers => _counted.where((v) => v.kind.isSubscription).length;

  /// Paid days and free first visits.
  int get daily => _counted.where((v) => !v.kind.isSubscription).length;

  @override
  List<Object?> get props => [visits, loaded];
}

/// Today's entries, kept live on a reception device that stays on all day.
///
/// The live feed can end for good (a failed reload after the network drops
/// closes it), so it is opened again with a growing delay. A device left on
/// overnight switches to the new day by itself.
class TodayVisitsCubit extends Cubit<TodayVisitsState> {
  TodayVisitsCubit(this._watchVisitsOn, this._clock) : super(const TodayVisitsState());

  final WatchVisitsOn _watchVisitsOn;
  final AppClock _clock;

  static const dayCheckEvery = Duration(minutes: 1);
  static const firstRetryAfter = Duration(seconds: 2);
  static const maxRetryAfter = Duration(seconds: 30);

  StreamSubscription<List<Visit>>? _subscription;
  Timer? _dayTimer;
  Timer? _retryTimer;
  DateTime? _day;
  int _failures = 0;

  void start() {
    if (_dayTimer != null) return;
    _subscribe();
    _dayTimer = Timer.periodic(dayCheckEvery, (_) {
      final day = _day;
      if (day != null && !_clock.now().isSameDay(day)) _subscribe();
    });
  }

  /// Reopens the feed, e.g. when the app returns to the foreground after
  /// the device slept and may have missed entries.
  void refresh() {
    if (_dayTimer != null && !isClosed) _subscribe();
  }

  void _subscribe() {
    _retryTimer?.cancel();
    unawaited(_subscription?.cancel());
    final day = _clock.now().dateOnly;
    if (_day != null && !day.isSameDay(_day!)) emit(const TodayVisitsState());
    _day = day;
    _subscription = _watchVisitsOn(day).listen(
      (visits) {
        _failures = 0;
        if (!isClosed) emit(TodayVisitsState(visits: visits, loaded: true));
      },
      // The last list stays on screen while the feed is reopened.
      onError: (Object _) => _retryLater(),
      onDone: _retryLater,
    );
  }

  void _retryLater() {
    // A failed reload reports the error and then ends the feed: retry once.
    if (isClosed || (_retryTimer?.isActive ?? false)) return;
    final seconds = math.min(firstRetryAfter.inSeconds << math.min(_failures, 5), maxRetryAfter.inSeconds);
    _failures++;
    _retryTimer = Timer(Duration(seconds: seconds), _subscribe);
  }

  @override
  Future<void> close() async {
    _dayTimer?.cancel();
    _retryTimer?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
