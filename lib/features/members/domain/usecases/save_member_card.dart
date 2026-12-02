import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../repositories/member_card_repository.dart';

class SaveMemberCard {
  const SaveMemberCard(this._cards);

  final MemberCardRepository _cards;

  Future<Result<void>> call(String memberId, Uint8List png) => _cards.save(memberId, png);
}
