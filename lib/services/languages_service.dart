import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// TODO: remove
class LanguagesService extends ChangeNotifier {
  bool isGermanOn = true;

  void changeLanguages() {
    isGermanOn = !isGermanOn;
    // LanguagesStore.setLanguage(isGermanOn);
    notifyListeners();
  }

  bool loadLanguages() {
    // isGermanOn = LanguagesStore.getLanguage() ?? true;
    notifyListeners();
    return isGermanOn;
  }

  void setLanguages(bool language) {
    isGermanOn = language;
    notifyListeners();
  }
}

enum AppLanguage {
  english,
  german,
}

class LanguagesStore {
  static const _keyLanguage = 'language';
  static SharedPreferences _preferences;
  static Future init() async =>
      _preferences = await SharedPreferences.getInstance();
  static Future setLanguage(AppLanguage language) async =>
      await _preferences.setInt(_keyLanguage, language.index);
  static AppLanguage getLanguage() =>
      AppLanguage.values.elementAt(_preferences.getInt(_keyLanguage) ?? 0);
  static Future<void> toggleLanguage() async {
    if (getLanguage() == AppLanguage.german) {
      await setLanguage(AppLanguage.english);
    } else {
      await setLanguage(AppLanguage.german);
    }
  }
}
