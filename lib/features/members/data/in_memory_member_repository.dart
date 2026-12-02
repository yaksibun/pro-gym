import '../../../core/error/failure.dart';
import '../../../core/result/result.dart';
import '../domain/entities/member.dart';
import '../domain/repositories/member_repository.dart';
import '../domain/value_objects/search_text.dart';

/// Demo storage that lives only while the app runs.
class InMemoryMemberRepository implements MemberRepository {
  InMemoryMemberRepository([Iterable<Member> seed = const []]) : _members = [...seed];

  final List<Member> _members;
  int _sequence = 0;

  static String _normalize(String s) => SearchText.normalize(s);

  @override
  Future<Result<Member>> getById(String id) async {
    for (final m in _members) {
      if (m.id == id) return Ok(m);
    }
    return Err(NotFoundFailure('member $id'));
  }

  @override
  Future<Result<Member>> getByCode(String code) async {
    for (final m in _members) {
      if (m.code == code) return Ok(m);
    }
    return Err(NotFoundFailure('code $code'));
  }

  @override
  Future<Result<List<Member>>> search(String query, {int limit = 5}) async {
    final q = _normalize(query.trim());
    final digits = query.replaceAll(RegExp(r'\D'), '');
    final hits = _members.where((m) {
      if (_normalize(m.fullName).contains(q)) return true;
      if (digits.isNotEmpty && digits == query.trim() && '${m.number}' == digits) return true;
      return digits.length >= 2 && m.phone.contains(digits);
    });
    return Ok(hits.take(limit).toList());
  }

  @override
  Future<Result<Member>> findByPhone(String phone) async {
    for (final m in _members) {
      if (m.phone == phone) return Ok(m);
    }
    return Err(NotFoundFailure('phone $phone'));
  }

  @override
  Future<Result<Member>> findByNumber(int number) async {
    for (final m in _members) {
      if (m.number == number) return Ok(m);
    }
    return Err(NotFoundFailure('number $number'));
  }

  List<Member> get all => List.unmodifiable(_members);

  @override
  Future<Result<Member>> update({
    required String id,
    required String fullName,
    required String phone,
    required Gender gender,
  }) async {
    final index = _members.indexWhere((m) => m.id == id);
    if (index < 0) return Err(NotFoundFailure('member $id'));
    final old = _members[index];
    final updated = Member(id: id, fullName: fullName, phone: phone, code: old.code, number: old.number, gender: gender);
    _members[index] = updated;
    return Ok(updated);
  }

  @override
  Future<Result<Member>> create({required String fullName, required String phone, required Gender gender}) async {
    _sequence++;
    // Same numbering as the database: after the highest number, from 1001.
    final next = _members.fold(1000, (high, m) => m.number > high ? m.number : high) + 1;
    final member = Member(
      id: 'new-$_sequence',
      fullName: fullName,
      phone: phone,
      code: 'PG-N${_sequence.toString().padLeft(5, '0')}',
      number: next,
      gender: gender,
    );
    _members.add(member);
    return Ok(member);
  }
}
