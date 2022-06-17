import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguagesService extends ChangeNotifier{
  bool isGermanOn = true;

  void changeLanguages(){
    isGermanOn = !isGermanOn;
    LanguagesStore.setLanguage(isGermanOn);
    notifyListeners();
  }
  bool loadLanguages(){
    isGermanOn = LanguagesStore.getLanguage() ?? true;
    notifyListeners();
    return isGermanOn;

  }
  void setLanguages(bool language){
    isGermanOn = language;
    notifyListeners();
  }

}

class LanguagesStore {
  static const _keyLanguage = 'setLanguage';
  static SharedPreferences _preferences;
  static Future init() async => _preferences = await SharedPreferences.getInstance();
  static Future setLanguage(bool selectedLanguage) async => await _preferences.setBool(_keyLanguage, selectedLanguage);
  static bool getLanguage()  => _preferences.getBool(_keyLanguage);


}
