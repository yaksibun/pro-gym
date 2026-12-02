import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../app/config.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/member.dart';
import '../qr_share/share_qr_button.dart';

/// The member's personal QR code with their name and ID.
/// Always black on white so any camera reads it.
class MemberQrCard extends StatelessWidget {
  const MemberQrCard({super.key, required this.member, this.size = 220});

  final Member member;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Semantics(
            label: '${l.memberQrTitle}: ${member.fullName}',
            image: true,
            child: QrImageView(
              data: member.code,
              size: size,
              backgroundColor: Colors.white,
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(member.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(
          [
            if (member.number > 0) l.memberNumber(member.number),
            Formatters.phone(member.phone),
            l.memberCode(member.code),
          ].join(' · '),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted, fontSize: 14, fontFeatures: [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}

/// How the member gets the QR: send it, or use the Telegram bot.
class MemberQrHint extends StatelessWidget {
  const MemberQrHint({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const bot = AppConfig.telegramBotUsername;
    return Text(
      bot.isEmpty ? l.memberQrHint : '${l.memberQrHint}\n${l.telegramBotHint('@$bot')}',
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.muted, height: 1.4),
    );
  }
}

Future<void> showMemberQrDialog(BuildContext context, Member member) {
  final l = context.l10n;
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.memberQrTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MemberQrCard(member: member),
            const SizedBox(height: 12),
            const MemberQrHint(),
          ],
        ),
      ),
      actions: [
        ShareQrButton(member: member),
        FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.close)),
      ],
    ),
  );
}
