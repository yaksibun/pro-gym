import 'dart:typed_data';

import '../../../../app/di/injection.dart';
import '../../domain/entities/member.dart';
import '../../domain/usecases/save_member_card.dart';
import 'member_qr_image.dart';

/// Renders the member's card (unless [png] is given) and stores it for the
/// Telegram bot. Fire-and-forget: a failed upload only means the bot falls
/// back to a plain QR code, so it never interrupts the admin.
Future<void> publishMemberCard(Member member, {Uint8List? png}) async {
  try {
    final bytes = png ?? await renderMemberQrPng(member);
    await sl<SaveMemberCard>()(member.id, bytes);
  } catch (_) {
    // Ignored on purpose, see above.
  }
}
