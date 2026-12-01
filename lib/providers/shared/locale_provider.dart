import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores the user's language preference and persists it between launches.
class LocaleProvider extends ChangeNotifier {
  static const String preferenceKey = 'app_locale';
  static const List<Locale> supportedLocales = [Locale('en'), Locale('es')];

  final SharedPreferences _preferences;
  Locale? _locale;

  LocaleProvider(this._preferences) : _locale = _readLocale(_preferences);

  /// The selected locale, or null when the device locale should be used.
  Locale? get locale => _locale;

  /// Changes the language and persists it. Null follows the device language.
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

  static Locale? _readLocale(SharedPreferences preferences) {
    final code = preferences.getString(preferenceKey);
    if (code == null) {
      return null;
    }
    final locale = Locale(code);
    return _isSupported(locale) ? locale : null;
  }

  static bool _isSupported(Locale locale) => supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );
}
