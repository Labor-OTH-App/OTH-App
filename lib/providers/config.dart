import 'package:flutter/material.dart';


class Config with ChangeNotifier {
  var _faculties = [];
  var _courses = [];

  var _selectedFaculty;

  void setSelectedFaculty(String value) {
    _selectedFaculty = value;
    notifyListeners();
  }

  String getSelectedFaculty() {
    return _selectedFaculty;
  }


  List<String> get faculties {
    return [..._faculties]; // Return deep copy to avoid changes
  }

  List<String> get courses {
    return [..._courses];
  }

  set selectedCourses(List<String> values) {
    selectedCourses = values;
    notifyListeners();
  }

  List<String> get selectedCourses {
    return selectedCourses;
  }


  void loadFaculties() {
    // Todo: Implement actual loading of the faculties
    _faculties = ["Informtaik/Mathematik", "Betriebswirtschaft", "Mikrosystemtechnik"];
  }

  void loadCourses() {
    // Todo: Implement actual loading of the courses
    _courses = ["Mathematik I", "Programmieren I"];
  }
}