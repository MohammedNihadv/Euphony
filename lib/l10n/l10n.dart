import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Shorthand accessor for localized UI strings across Euphony widgets.
extension EuphonyL10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Human-readable native labels for locale codes supported by [AppLocalizations].
String localeDisplayName(Locale locale, {required String systemLabel}) {
  return switch (locale.languageCode) {
    'en' => 'English',
    'fr' => 'Français',
    'es' => 'Español',
    'de' => 'Deutsch',
    'it' => 'Italiano',
    'pt' => 'Português',
    'hi' => 'हिन्दी',
    'ml' => 'മലയാളം',
    'ar' => 'العربية',
    'ja' => '日本語',
    'ko' => '한국어',
    'zh' => '中文',
    'ru' => 'Русский',
    'tr' => 'Türkçe',
    'id' => 'Bahasa Indonesia',
    _ => locale.toLanguageTag().toUpperCase(),
  };
}
