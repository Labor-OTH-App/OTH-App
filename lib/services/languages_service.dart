
import 'package:flutter/material.dart';

class LanguagesService extends ChangeNotifier{
  bool isGermanOn = true;

  void changeLanguages(){
    isGermanOn = !isGermanOn;
    notifyListeners();
  }
}