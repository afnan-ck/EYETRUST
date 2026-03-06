import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider with ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final String? languageCode = prefs.getString('language_code');
    if (languageCode != null) {
      _locale = Locale(languageCode);
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
  }

  // Sample Dictionary for "Profile" translation
  String translate(String key) {
    if (key == 'Profile') {
      switch (_locale.languageCode) {
        case 'hi':
          return 'प्रोफ़ाइल (Profile)';
        case 'ta':
          return 'சுயவிவரம் (Profile)';
        case 'ml':
          return 'പ്രൊഫൈൽ (Profile)';
        case 'es':
          return 'Perfil';
        case 'fr':
          return 'Profil';
        default:
          return 'Profile';
      }
    }
    return key;
  }
}
