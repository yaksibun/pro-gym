import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../format/formatters.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get languageCode => Localizations.localeOf(this).languageCode;

  /// 350000 → "350 000 soʻm" / "350 000 сум".
  String money(int amount) => l10n.money(Formatters.money(amount));
}
