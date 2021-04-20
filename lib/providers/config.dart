import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http2/transport.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:shared_preferences/shared_preferences.dart';

// TODO: restructure config to use faculty bloc and service
class Config with ChangeNotifier {
  List<Map<String, String>> _faculties = [];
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
  bool _isNotificationNews = true;
  bool _isNotificationJobs = true;

  final backendUrl = "https://im-vm-031.oth-regensburg.de/";

  Future<bool> checkForStoredConfig() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey("configData")) {
      final extractedConfigData = json.decode(prefs.getString("configData"));

      _selectedFaculty = extractedConfigData["selectedFaculty"];

      if (prefs.containsKey("notificationValueNews") &&
          prefs.containsKey("notificationValueJobs")) {
        _isNotificationNews = prefs.getBool("notificationValueNews");
        _isNotificationJobs = prefs.getBool("notificationValueJobs");
      }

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
    if (faculties.length > 0) {
      for (Faculty f in faculties) {
        if (f.identifier == _selectedFaculty || _selectedFaculty == "EXT")
          f.selectedInFeed = true;
      }
      await FacultyStore.instance.update(faculties, saveFeedSelection: false);
    } else {
      await FacultyStore.instance.insert([
        Faculty(
            identifier: _selectedFaculty,
            selectedInFeed: true,
            name: "",
            feeds: [])
      ]);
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

  bool isNotificationNews() {
    return _isNotificationNews;
  }

  bool isNotificationJobs() {
    return _isNotificationJobs;
  }

  List<Map<String, String>> get faculties {
    return _faculties;
  }

  Future<void> loadFaculties() async {
    try {
      var uri = Uri.parse(backendUrl + "v1/faculty");

      var transport = new ClientTransportConnection.viaSocket(
        await SecureSocket.connect(
          uri.host,
          uri.port,
          supportedProtocols: ['h2'],
        ),
      );

      var stream = transport.makeRequest(
        [
          new Header.ascii(':method', 'GET'),
          new Header.ascii(':path', uri.path),
          new Header.ascii(':scheme', uri.scheme),
          new Header.ascii(':authority', uri.host),
        ],
        endStream: true,
      );

      await for (var message in stream.incomingMessages) {
        var statusCode;
        if (message is HeadersStreamMessage) {
          for (var header in message.headers) {
            var name = utf8.decode(header.name);
            if (name == ':status:') {
              statusCode = utf8.decode(header.value);
            }
          }
        } else if (message is DataStreamMessage) {
          // Use [message.bytes] (but respect 'content-encoding' header)
          String content = utf8.decode(message.bytes);

          if (statusCode == 200) {
            final responseData =
                List<Map<dynamic, dynamic>>.from(json.decode(content));

            // Manually parsing the response JSON because otherwise the data types were wrong
            List<Map<String, String>> parsedData = [];
            responseData.forEach((element) {
              parsedData.add({
                "id": element["identifier"] as String,
                "name": element["name"] as String
              });
            });

            print(parsedData);

            _faculties = parsedData;
            _faculties.add({"id": "EXT", "name": "Extern"});
          } else {
            // An error occurred, setting _faculties do hardcoded default
            _faculties = _defaultFaculties;
          }
        }
      }
      await transport.finish();
    } catch (error) {
      // An error occurred, setting _faculties do hardcoded default
      _faculties = _defaultFaculties;
    } finally {
      notifyListeners();
    }
  }

  Future<void> setNotificationValueJobs(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("notificationValueJobs", value);
    _isNotificationJobs = value;
    notifyListeners();
  }

  Future<void> setNotificationValueNews(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("notificationValueNews", value);
    _isNotificationNews = value;
    notifyListeners();
  }
}
