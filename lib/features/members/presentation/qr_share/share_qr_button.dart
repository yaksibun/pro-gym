import 'dart:async';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/config.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../domain/entities/member.dart';
import 'member_qr_image.dart';
import 'publish_member_card.dart';

/// Opens the phone's share sheet (Telegram, WhatsApp, SMS...) with the
/// member's QR card, so the admin can send it straight to the member.
class ShareQrButton extends StatefulWidget {
  const ShareQrButton({super.key, required this.member, this.expand = false});

  final Member member;
  final bool expand;

  @override
  State<ShareQrButton> createState() => _ShareQrButtonState();
}

class _ShareQrButtonState extends State<ShareQrButton> {
  bool _busy = false;

  Future<void> _share() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final box = context.findRenderObject() as RenderBox?;
    // iPad needs to know where the share popover points.
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final member = widget.member;

    setState(() => _busy = true);
    try {
      final png = await renderMemberQrPng(member);
      // Keep the bot's copy of the card up to date (older members get one now).
      unawaited(publishMemberCard(member, png: png));
      const bot = AppConfig.telegramBotUsername;
      final text = [
        l.qrShareText(member.firstName),
        if (bot.isNotEmpty) l.qrShareBotLine('https://t.me/$bot'),
      ].join('\n\n');
      await SharePlus.instance.share(ShareParams(
        text: text,
        files: [XFile.fromData(png, mimeType: 'image/png')],
        fileNameOverrides: ['pro-gym-${member.code}.png'],
        sharePositionOrigin: origin,
      ));
    } catch (_) {
      messenger?.showSnackBar(SnackBar(content: Text(l.qrShareFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton.icon(
      onPressed: _busy ? null : _share,
      icon: _busy
          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.send_rounded),
      label: Text(context.l10n.actionSendQr),
    );
    return widget.expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
