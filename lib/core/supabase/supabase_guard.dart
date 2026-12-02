import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../error/failure.dart';
import '../logging/app_talker.dart';
import '../result/result.dart';

/// Runs a Supabase call and turns any exception into a [Failure].
/// Every failure is logged, so it shows in the in-app log screen.
Future<Result<T>> guard<T>(Future<T> Function() call) async {
  try {
    return Ok(await call());
  } on PostgrestException catch (e, stack) {
    appTalker.handle(e, stack, 'Supabase query failed: ${e.code} ${e.message}');
    return Err(StorageFailure('postgrest ${e.code}: ${e.message}'));
  } on StorageException catch (e, stack) {
    appTalker.handle(e, stack, 'Supabase storage failed: ${e.statusCode} ${e.message}');
    return Err(StorageFailure('storage ${e.statusCode}: ${e.message}'));
  } on AuthException catch (e, stack) {
    appTalker.handle(e, stack, 'Supabase auth failed: ${e.statusCode} ${e.message}');
    return Err(StorageFailure('auth ${e.statusCode}: ${e.message}'));
  } catch (e, stack) {
    appTalker.handle(e, stack, 'Unexpected data error');
    return Err(UnexpectedFailure(e.toString()));
  }
}

/// Postgres `date` <-> Dart.
abstract final class DbDate {
  static final _format = DateFormat('yyyy-MM-dd');

  static String encode(DateTime day) => _format.format(day);

  /// A date-only string parses to local midnight.
  static DateTime decode(Object? value) => DateTime.parse(value as String);
}

/// Postgres `time` ("07:00:00") <-> time of day.
abstract final class DbTime {
  static String? encode(Duration? time) {
    if (time == null) return null;
    final h = time.inHours.toString().padLeft(2, '0');
    final m = (time.inMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  static Duration? decode(Object? value) {
    if (value == null) return null;
    final parts = (value as String).split(':');
    return Duration(hours: int.parse(parts[0]), minutes: int.parse(parts[1]));
  }
}
