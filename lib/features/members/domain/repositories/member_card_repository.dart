import 'dart:typed_data';

import '../../../../core/result/result.dart';

/// Stores the rendered member card (PNG) so the Telegram bot can send the
/// same card the app shows.
abstract interface class MemberCardRepository {
  Future<Result<void>> save(String memberId, Uint8List png);
}
