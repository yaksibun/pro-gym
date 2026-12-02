import 'package:flutter/material.dart';

import '../../../app/di/injection.dart';
import '../../../core/l10n/l10n_x.dart';
import '../../members/domain/entities/member.dart';
import '../domain/entities/visit.dart';
import '../domain/usecases/check_in_member.dart';
import 'widgets/check_in_result_dialog.dart';

/// Checks a member in from anywhere (Members screen, new member dialog) and
/// shows the same result dialog as the reception screen.
Future<void> checkInAndShowResult(BuildContext context, Member member) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final errorText = context.l10n.errorGeneric;
  final result = await sl<CheckInMember>().checkIn(member, method: CheckInMethod.search);
  if (!context.mounted) return;
  await result.fold(
    err: (_) async => messenger?.showSnackBar(SnackBar(content: Text(errorText))),
    ok: (outcome) => showCheckInResultDialog(context, outcome),
  );
}
