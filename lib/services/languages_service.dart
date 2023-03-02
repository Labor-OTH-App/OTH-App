import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  en,
  de,
}

class LanguagesStore extends ChangeNotifier {
  LanguagesStore() {
    unawaited(init());
  }

  static const _keyLanguage = 'language';
  SharedPreferences _preferences;

  Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _preferences?.setInt(_keyLanguage, language.index);
    notifyListeners();
  }

  AppLanguage getLanguage() => AppLanguage.values
      .elementAt(_preferences?.getInt(_keyLanguage) ?? AppLanguage.de.index);

  Future<void> toggleLanguage() async {
    if (getLanguage() == AppLanguage.de) {
      await setLanguage(AppLanguage.en);
    } else {
      await setLanguage(AppLanguage.de);
    }
  }
}
