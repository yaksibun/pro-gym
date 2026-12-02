import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/supabase/supabase_guard.dart';
import '../domain/entities/member.dart';
import '../domain/repositories/member_repository.dart';
import '../domain/value_objects/search_text.dart';

const genderCodes = {Gender.male: 'male', Gender.female: 'female'};

Gender? genderFromCode(Object? code) => switch (code) {
      'male' => Gender.male,
      'female' => Gender.female,
      _ => null,
    };

Member memberFromRow(Map<String, dynamic> row) => Member(
      id: row['id'] as String,
      fullName: row['full_name'] as String,
      phone: row['phone'] as String,
      code: row['code'] as String,
      number: row['member_no'] as int? ?? 0,
      gender: genderFromCode(row['gender']),
    );

class SupabaseMemberRepository implements MemberRepository {
  const SupabaseMemberRepository(this._db);

  final SupabaseClient _db;

  static const _columns = 'id, full_name, phone, code, member_no, gender';

  SupabaseQueryBuilder get _members => _db.from('members');

  @override
  Future<Result<Member>> getById(String id) =>
      _single(() => _members.select(_columns).eq('id', id).maybeSingle(), 'member $id');

  @override
  Future<Result<Member>> getByCode(String code) =>
      _single(() => _members.select(_columns).eq('code', code).maybeSingle(), 'code $code');

  @override
  Future<Result<List<Member>>> search(String query, {int limit = 5}) async {
    // Characters that would break PostgREST's or() syntax are dropped.
    final name = SearchText.normalize(query.trim()).replaceAll(RegExp(r'[,()"\\%*]'), ' ').trim();
    final digits = query.replaceAll(RegExp(r'\D'), '');
    final filters = [
      if (name.isNotEmpty) 'search_name.ilike."%$name%"',
      if (digits.length >= 2) 'phone.like."%$digits%"',
      // "1027" is also a member number.
      if (digits.isNotEmpty && digits.length <= 6 && digits == query.trim()) 'member_no.eq.$digits',
    ];
    if (filters.isEmpty) return const Ok([]);
    return _list(() => _members.select(_columns).or(filters.join(',')).order('full_name').limit(limit));
  }

  @override
  Future<Result<Member>> findByNumber(int number) =>
      _single(() => _members.select(_columns).eq('member_no', number).maybeSingle(), 'number $number');

  @override
  Future<Result<Member>> findByPhone(String phone) =>
      _single(() => _members.select(_columns).eq('phone', phone).maybeSingle(), 'phone $phone');

  @override
  Future<Result<Member>> create({required String fullName, required String phone, required Gender gender}) async =>
      _explainDuplicate(
        phone,
        await guard(() async {
          final row = await _members
              .insert({'full_name': fullName, 'phone': phone, 'gender': genderCodes[gender]})
              .select(_columns)
              .single();
          return memberFromRow(row);
        }),
      );

  /// The unique phone index refused the row (another device added the same
  /// person a moment ago): say who already has the number.
  Future<Result<Member>> _explainDuplicate(String phone, Result<Member> result) async {
    if (result case Err(failure: StorageFailure(:final details?)) when details.contains('23505')) {
      if (await findByPhone(phone) case Ok(value: final existing)) {
        return Err(MemberExistsFailure(name: existing.fullName, number: existing.number, details: details));
      }
    }
    return result;
  }

  @override
  Future<Result<Member>> update({
    required String id,
    required String fullName,
    required String phone,
    required Gender gender,
  }) async =>
      _explainDuplicate(phone, await guard(() async {
        final row = await _members
            .update({'full_name': fullName, 'phone': phone, 'gender': genderCodes[gender]})
            .eq('id', id)
            .select(_columns)
            .single();
        return memberFromRow(row);
      }));

  Future<Result<Member>> _single(Future<Map<String, dynamic>?> Function() query, String what) async {
    final result = await guard(query);
    return switch (result) {
      Ok(value: final row?) => Ok(memberFromRow(row)),
      Ok() => Err(NotFoundFailure(what)),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<List<Member>>> _list(Future<List<Map<String, dynamic>>> Function() query) async =>
      (await guard(query)).map((rows) => rows.map(memberFromRow).toList());
}
