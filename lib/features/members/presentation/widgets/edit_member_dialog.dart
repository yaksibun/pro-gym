import 'package:flutter/material.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/format/uz_phone_input_formatter.dart';
import '../../../../core/l10n/l10n_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/uz_phone_field.dart';
import '../../domain/entities/member.dart';
import 'gender_picker.dart';

typedef SaveMember = Future<Failure?> Function(String fullName, String phone, Gender? gender);

/// Edits name, phone and gender. [onSave] returns a failure to show, or null to close.
Future<bool> showEditMemberDialog(BuildContext context, Member member, SaveMember onSave) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _EditMemberDialog(member: member, onSave: onSave),
  );
  return saved ?? false;
}

class _EditMemberDialog extends StatefulWidget {
  const _EditMemberDialog({required this.member, required this.onSave});

  final Member member;
  final SaveMember onSave;

  @override
  State<_EditMemberDialog> createState() => _EditMemberDialogState();
}

class _EditMemberDialogState extends State<_EditMemberDialog> {
  late final _name = TextEditingController(text: widget.member.fullName);
  late final _phone = TextEditingController(
    text: UzPhoneInputFormatter.format(widget.member.phone.startsWith('998') ? widget.member.phone.substring(3) : widget.member.phone),
  );
  late Gender? _gender = widget.member.gender;
  Failure? _failure;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final failure = await widget.onSave(_name.text, _phone.text, _gender);
    if (!mounted) return;
    if (failure == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _failure = failure;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final failure = _failure;
    String? nameError;
    String? phoneError;
    String? genderError;
    if (failure case MemberExistsFailure(:final name, :final number)) {
      phoneError = l.validationMemberExists(name, number);
    }
    if (failure case ValidationFailure(:final reason)) {
      nameError = reason == ValidationReason.nameRequired ? l.validationNameRequired : null;
      phoneError = reason == ValidationReason.phoneInvalid ? l.validationPhoneInvalid : null;
      genderError = reason == ValidationReason.genderRequired ? l.validationGenderRequired : null;
    }

    return AlertDialog(
      title: Text(l.editMemberTitle),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.fieldName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
            const SizedBox(height: 6),
            TextField(
              controller: _name,
              enabled: !_saving,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(errorText: nameError),
            ),
            const SizedBox(height: 14),
            Text(l.fieldPhone, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
            const SizedBox(height: 6),
            UzPhoneField(controller: _phone, enabled: !_saving, errorText: phoneError),
            const SizedBox(height: 14),
            Text(l.genderLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
            const SizedBox(height: 6),
            GenderPicker(selected: _gender, enabled: !_saving, onChanged: (g) => setState(() => _gender = g)),
            if (genderError != null) ...[
              const SizedBox(height: 6),
              Text(genderError, style: TextStyle(color: StatusTone.danger.fg, fontSize: 13)),
            ],
            if (failure != null && failure is! ValidationFailure && failure is! MemberExistsFailure) ...[
              const SizedBox(height: 12),
              Text(l.errorGeneric, style: TextStyle(color: StatusTone.danger.fg, fontWeight: FontWeight.w600)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(false), child: Text(l.cancel)),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l.memberSave),
        ),
      ],
    );
  }
}
