import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../domain/gym_settings.dart';

/// The single row of `gym_settings` (supabase/pricing.sql).
class SupabaseGymSettingsRepository implements GymSettingsRepository {
  const SupabaseGymSettingsRepository(this._db);

  final SupabaseClient _db;

  static GymSettings _fromRow(Map<String, dynamic>? row) =>
      GymSettings(firstVisitFree: row?['first_visit_free'] as bool? ?? true);

  @override
  Future<Result<GymSettings>> get() async =>
      (await guard(() => _db.from('gym_settings').select('first_visit_free').maybeSingle())).map(_fromRow);

  @override
  Future<Result<GymSettings>> save(GymSettings settings) async => (await guard(
        () => _db
            .from('gym_settings')
            .update({
              'first_visit_free': settings.firstVisitFree,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            })
            .eq('id', true)
            .select('first_visit_free')
            .single(),
      ))
          .map(_fromRow);
}

class InMemoryGymSettingsRepository implements GymSettingsRepository {
  InMemoryGymSettingsRepository([this._settings = const GymSettings()]);

  GymSettings _settings;

  @override
  Future<Result<GymSettings>> get() async => Ok(_settings);

  @override
  Future<Result<GymSettings>> save(GymSettings settings) async => Ok(_settings = settings);
}
