import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../repositories/member_repository.dart';

/// One member per phone number: `null` when [phone] is free (or belongs to
/// [exceptMemberId], who is being edited), otherwise the failure naming the
/// member who has it. The database's unique index backs this up.
Future<Failure?> phoneTakenBy(MemberRepository members, String phone, {String? exceptMemberId}) async =>
    switch (await members.findByPhone(phone)) {
      Ok(value: final m) when m.id != exceptMemberId => MemberExistsFailure(name: m.fullName, number: m.number),
      Ok() || Err(failure: NotFoundFailure()) => null,
      Err(:final failure) => failure,
    };
