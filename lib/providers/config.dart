import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class Config with ChangeNotifier {
  var _faculties = [];
  var _selectedFaculty = "";

  Future<bool> checkForStoredConfig() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey("configData")) {
      final extractedConfigData = json.decode(prefs.getString("configData"));

      _selectedFaculty = extractedConfigData["selectedFaculty"];

      print(_selectedFaculty);

      return true;
    }
    return false;
  }

  Future<void> storeConfigData() async {
    final prefs = await SharedPreferences.getInstance();
    final configData = json.encode({
      "selectedFaculty": _selectedFaculty,
    });
    prefs.setString("configData", configData);
  }

  // Had to use "manual" type of setters/getters here because the dart syntax
  // caused problems while loading the data onto the screen (I have no idea why)
  void setSelectedFaculty(String value) {
    _selectedFaculty = value;
    notifyListeners();
  }

  String getSelectedFaculty() {
    return _selectedFaculty == "" ? null : _selectedFaculty;
  }

  List<String> get faculties {
    return [..._faculties]; // Return deep copy to avoid changes
  }

  void loadFaculties() {
    // Todo: Implement actual loading of the faculties
    _faculties = ["Informatik/Mathematik", "Betriebswirtschaft", "Mikrosystemtechnik"];
  }
}