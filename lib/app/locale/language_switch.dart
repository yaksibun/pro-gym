import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import 'locale_cubit.dart';

/// Segmented UZ | RU switch.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key, this.onDark = true, this.expanded = false, this.height = 34});

  final bool onDark;

  /// Stretch the two halves to the available width (sidebar).
  final bool expanded;
  final double height;

  static const _labels = {'uz': 'UZ', 'ru': 'RU'};

  @override
  Widget build(BuildContext context) {
    final current = context.watch<LocaleCubit>().state;
    final track = onDark ? AppColors.dark2 : AppColors.surface;
    final activeBg = onDark ? AppColors.onDark : AppColors.ink;
    final activeFg = onDark ? AppColors.ink : AppColors.onDark;
    final idleFg = onDark ? AppColors.onDarkMuted : AppColors.muted;

    Widget segment(Locale locale) {
      final selected = locale == current;
      final button = Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => context.read<LocaleCubit>().select(locale),
            child: Container(
              height: height,
              constraints: const BoxConstraints(minWidth: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                _labels[locale.languageCode]!,
                style: TextStyle(
                  color: selected ? activeFg : idleFg,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      );
      return expanded ? Expanded(child: button) : button;
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: track,
        borderRadius: BorderRadius.circular(10),
        border: onDark ? null : Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: LocaleCubit.supported.map(segment).toList(),
      ),
    );
  }
}
