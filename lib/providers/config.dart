import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

// TODO: restructure config to use faculty bloc and service
class Config with ChangeNotifier {
  var _faculties = [];
  final _defaultFaculties = [
    {'id': 'ANK', 'name': 'Angewandte Natur- und Kulturwissenschaften'},
    {'id': 'ARC', 'name': 'Architektur'},
    {'id': 'BAU', 'name': 'Bauingenieurwesen'},
    {'id': 'BW', 'name': 'Betriebswirtschaft'},
    {'id': 'EI', 'name': 'Elektro- und Informationstechnik'},
    {'id': 'MB', 'name': 'Maschinenbau'},
    {'id': 'ASG', 'name': 'Angewandte Sozial- und Gesundheitswissenschaften'},
    {'id': 'IM', 'name': 'Informatik und Mathematik'},
    {'id': 'AL', 'name': 'Alumni'},
    {'id': 'EXT', 'name': 'Extern'}
  ];

  var _selectedFaculty = "";

  final backendUrl = "https://im-vm-031.oth-regensburg.de/";

  Future<bool> checkForStoredConfig() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey("configData")) {
      final extractedConfigData = json.decode(prefs.getString("configData"));

      _selectedFaculty = extractedConfigData["selectedFaculty"];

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
    List<Faculty> faculties = await FacultyStore.instance.getAll();
    if(faculties.length > 0) {
      for(Faculty f in faculties) {
        if(f.identifier == _selectedFaculty || _selectedFaculty == "EXT")
          f.selectedInFeed = true;
      }
      await FacultyStore.instance.update(faculties, saveFeedSelection: false);
    } else {
      await FacultyStore.instance.insert(
          [
            Faculty(identifier: _selectedFaculty, selectedInFeed: true, name: "", feeds: [])
          ]
      );
    }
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

  List<Map<String, String>> get faculties {
    return [..._faculties]; // Return deep copy to avoid direct changes via reference
  }

  Future<void> loadFaculties() async {
    final facultyUrl = backendUrl + "v1/faculty";

    try {
      final response = await http.get(facultyUrl).timeout(Duration(seconds: 2));

      if (response.statusCode == 200) {
        final responseData = List<Map<dynamic, dynamic>>.from(
            json.decode(response.body));

        // Manually parsing the response JSON because otherwise the data types were wrong
        List<Map<String, String>> parsedData = [];
        responseData.forEach((element) {
          parsedData.add({
            "id": element["identifier"] as String,
            "name": element["name"] as String
          });
        });

        _faculties = parsedData;
        _faculties.add({
          "id": "EXT",
          "name": "Extern"
        });
      }
      else {
        // An error occurred, setting _faculties do hardcoded default
        _faculties = _defaultFaculties;
      }
    }
    catch (error) {
      // An error occurred, setting _faculties do hardcoded default
      _faculties = _defaultFaculties;
    }
    finally {
      notifyListeners();
    }
  }
}