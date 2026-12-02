import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_x.dart';
import '../../domain/entities/member.dart';

/// Erkak / Ayol. Nothing is selected until the admin picks, so the price
/// is never charged for a guessed gender.
class GenderPicker extends StatelessWidget {
  const GenderPicker({super.key, required this.selected, required this.onChanged, this.enabled = true});

  final Gender? selected;
  final ValueChanged<Gender> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<Gender>(
        emptySelectionAllowed: true,
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
        segments: [
          ButtonSegment(value: Gender.male, label: Text(l.genderMale), icon: const Icon(Icons.man_rounded)),
          ButtonSegment(value: Gender.female, label: Text(l.genderFemale), icon: const Icon(Icons.woman_rounded)),
        ],
        selected: {?selected},
        onSelectionChanged: enabled ? (s) => s.isEmpty ? null : onChanged(s.first) : null,
      ),
    );
  }
}
