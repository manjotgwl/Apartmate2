import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores the user's language preference and persists it between launches.
class LocaleProvider extends ChangeNotifier {
  /// The SharedPreferences key the language code is saved under.
  static const String preferenceKey = 'app_locale';

  /// The languages the app can switch between.
  static const List<Locale> supportedLocales = [Locale('en'), Locale('es')];

  /// Where the chosen language is saved on the phone.
  final SharedPreferences _preferences;

  /// The chosen locale, or null to follow the device language.
  Locale? _locale;

  /// Creates the provider and restores the saved language, if any.
  ///
  /// params:
  /// - preferences: the phone's saved settings
  LocaleProvider(this._preferences) : _locale = _readLocale(_preferences);

  /// The selected locale, or null when the device locale should be used.
  Locale? get locale => _locale;

  /// Changes the language and persists it. Null follows the device language.
  ///
  /// params:
  /// - locale: the new language, or null for the device language
  Future<void> setLocale(Locale? locale) async {
    if (locale != null && !_isSupported(locale)) {
      return;
    }
    _locale = locale;
    notifyListeners();
    if (locale == null) {
      await _preferences.remove(preferenceKey);
    } else {
      await _preferences.setString(preferenceKey, locale.languageCode);
    }
  }

  /// Reads the saved language, or null if none is saved or it isn't supported.
  ///
  /// params:
  /// - preferences: the phone's saved settings
  static Locale? _readLocale(SharedPreferences preferences) {
    final code = preferences.getString(preferenceKey);
    if (code == null) {
      return null;
    }
    final locale = Locale(code);
    return _isSupported(locale) ? locale : null;
  }

  /// Whether the app has translations for the locale's language.
  ///
  /// params:
  /// - locale: the locale to check
  static bool _isSupported(Locale locale) => supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );
}
