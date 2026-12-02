import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../domain/repositories/member_card_repository.dart';

/// Private bucket `member-cards`, one file per member: `<member id>.png`.
/// Must match supabase/storage.sql and the telegram-bot function.
class SupabaseMemberCardRepository implements MemberCardRepository {
  const SupabaseMemberCardRepository(this._db);

  final SupabaseClient _db;

  static const bucket = 'member-cards';

  @override
  Future<Result<void>> save(String memberId, Uint8List png) => guard(() => _db.storage.from(bucket).uploadBinary(
        '$memberId.png',
        png,
        fileOptions: const FileOptions(contentType: 'image/png', upsert: true),
      ));
}

/// Without Supabase there is no bot to read the card.
class NoopMemberCardRepository implements MemberCardRepository {
  const NoopMemberCardRepository();

  @override
  Future<Result<void>> save(String memberId, Uint8List png) async => const Ok(null);
}
