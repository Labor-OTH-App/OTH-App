import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class Config with ChangeNotifier {
  var _faculties = [];
  var _courses = [];

  var _selectedFaculty;
  List<String> _selectedCourses;
  var loaded = false;

  bool get alreadyConfigured {
    return _selectedFaculty != null && _selectedCourses != null && loaded;
  }

  Future<bool> checkForStoredConfig() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey("configData")) {
      final extractedConfigData = json.decode(prefs.getString("configData"));

      _selectedFaculty = extractedConfigData["selectedFaculty"];
      _selectedCourses = List<String>.from(extractedConfigData["selectedCourses"]);

      print(_selectedFaculty);
      print(_selectedCourses);

      notifyListeners();
      loaded = true;
      return true;
    }
    return false;
  }

  Future<void> storeConfigData() async {
    final prefs = await SharedPreferences.getInstance();
    final configData = json.encode({
      "selectedFaculty": _selectedFaculty == null ? "" : _selectedFaculty,
      "selectedCourses": _selectedCourses == null ? [] : _selectedCourses,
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

  void setSelectedCourse(List<String> courses) {
    _selectedCourses = courses;
  }

  void addSelectedCourse(String course) {
    if (_selectedCourses == null) _selectedCourses = [];
    _selectedCourses.add(course);
    notifyListeners();
  }

  void removeSelectedCourse(String course) {
    if (_selectedCourses != null) {
      _selectedCourses.remove(course);
      notifyListeners();
    }
  }

  List<String> getSelectedCourses() {
    return _selectedCourses == null ? [] : _selectedCourses;
  }

  List<String> get faculties {
    return [..._faculties]; // Return deep copy to avoid changes
  }

  List<String> get courses {
    return [..._courses];
  }

  void loadFaculties() {
    // Todo: Implement actual loading of the faculties
    _faculties = ["Informatik/Mathematik", "Betriebswirtschaft", "Mikrosystemtechnik"];
  }

  void loadCourses() {
    // Todo: Implement actual loading of the courses
    _courses = ["Mathematik I", "Programmieren I", "Algorithmen",
                "Betriebssysteme", "Kommunikationssysteme", "Verteilte Systeme",
                "Compilerbau"];
  }
}