import 'package:flutter/material.dart';


class Config with ChangeNotifier {
  var _faculties = [];
  var _courses = [];

  var _selectedFaculty;
  List<String> _selectedCourses = [];

  void setSelectedFaculty(String value) {
    print("Faculty: $_selectedFaculty");
    _selectedFaculty = value;
    notifyListeners();
  }

  String getSelectedFaculty() {
    return _selectedFaculty;
  }

  void addSelectedCourse(String course) {
    print("Courses: $_selectedCourses");
    _selectedCourses.add(course);
    notifyListeners();
  }

  void removeSelectedCourse(String course) {
    print("Courses: $_selectedCourses");
    _selectedCourses.remove(course);
    notifyListeners();
  }

  List<String> getSelectedCourses() {
    return _selectedCourses;
  }

  List<String> get faculties {
    return [..._faculties]; // Return deep copy to avoid changes
  }

  List<String> get courses {
    return [..._courses];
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