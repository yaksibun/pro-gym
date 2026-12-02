import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';

enum UnknownCodeAction { search, sellDailyPass }

/// "QR kod tanilmadi" — offers search or a daily pass instead.
Future<UnknownCodeAction?> showUnknownCodeDialog(BuildContext context) {
  final l = context.l10n;
  const tone = StatusTone.neutral;
  return showDialog<UnknownCodeAction>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: tone.bg,
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(color: AppColors.muted, shape: BoxShape.circle),
                    child: const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.resultUnknown.toUpperCase(),
                          style: TextStyle(color: tone.fg, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.7),
                        ),
                        Text(
                          l.titleUnknownQr,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: tone.strong, fontSize: 19),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: tone.strong),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.unknownQrBody, style: const TextStyle(color: AppColors.muted, fontSize: 14, height: 1.5)),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.ink),
                    onPressed: () => Navigator.of(context).pop(UnknownCodeAction.search),
                    child: Text(l.actionSearchInstead),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(UnknownCodeAction.sellDailyPass),
                    child: Text(l.sellDailyPass),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
