// lib/l10n/app_strings.dart
// Lightweight, instant, 100% offline English/French localization helper.
// Automatically reacts to LocaleProvider changes via Localizations.localeOf(context).

import 'package:flutter/material.dart';

extension AcademiaL10nContext on BuildContext {
  bool get isFrench {
    final locale = Localizations.maybeLocaleOf(this);
    return locale?.languageCode.toLowerCase().startsWith('fr') ?? false;
  }

  /// Picks [fr] when the active locale is French, otherwise [en].
  String tr(String en, String fr) => isFrench ? fr : en;
}
