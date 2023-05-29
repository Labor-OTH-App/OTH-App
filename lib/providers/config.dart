import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:http2/transport.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/helpers/theme_helper.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:shared_preferences/shared_preferences.dart';

// TODO(unknown): restructure config to use faculty bloc and service
class Config extends ChangeNotifier {
  final backendUrl = 'https://im-vm-103-production.hs-regensburg.de/';

  List<Map<String, String>> get faculties => _faculties;
  List<Map<String, String>> _faculties = [];

  String get selectedFaculty =>
      _selectedFaculty == '' ? null : _selectedFaculty;

  String get selectedColor => _selectedColor == '' ? null : _selectedColor;

  String _selectedFaculty = '';
  String _selectedColor = '';
  ThemeData themeData = ThemeHelper.getDynamicFacultyTheme('');

  Future<bool> isAppConfigured() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey('configData')) {
      final extractedConfigData =
          Map<String, dynamic>.from(json.decode(prefs.getString('configData')));

      _selectedFaculty = extractedConfigData['selectedFaculty'];
      _selectedColor = extractedConfigData['selectedColor'];
      themeData = ThemeHelper.getDynamicFacultyTheme(_selectedColor);

      return true;
    }

    return false;
  }

  Future<void> storeFacultyConfigData(String newFaculty) async {
    // Updating selected Faculty
    final prefs = await SharedPreferences.getInstance();
    final configData = json.encode(
      {'selectedFaculty': newFaculty, 'selectedColor': selectedColor},
    );
    unawaited(prefs.setString('configData', configData));
    _selectedFaculty = newFaculty;

    // Updating selectedInFeed of selected Faculty
    final faculties = await FacultyStore.instance.getAll();
    if (faculties.isNotEmpty) {
      for (final faculty in faculties) {
        if (faculty.identifier == newFaculty || newFaculty == 'EXT') {
          faculty.selectedInFeed = true;
        }
      }

      await FacultyStore.instance.update(faculties, saveFeedSelection: false);
    } else {
      await FacultyStore.instance.insert([
        Faculty(
          identifier: newFaculty,
          selectedInFeed: true,
          name: '',
          feeds: <Feed>[],
        )
      ]);
    }
  }

  Future<void> storeColorConfigData(String color) async {
    _selectedColor = color;
    themeData = ThemeHelper.getDynamicFacultyTheme(color);

    // Updating selected Faculty
    final prefs = await SharedPreferences.getInstance();
    final configData = json.encode(
      {'selectedFaculty': _selectedFaculty, 'selectedColor': color},
    );
    unawaited(prefs.setString('configData', configData));
    notifyListeners();
  }

  Future<void> loadFaculties(BuildContext context) async {
    final loc = AppLocalizations.of(context);
    final defaultFaculties = <Map<String, String>>[
      {
        'id': 'ANK',
        'name': loc.faculty_applied_natural_sciences_and_cultural_studies
      },
      {'id': 'ARC', 'name': loc.faculty_architecture},
      {'id': 'BAU', 'name': loc.faculty_civil_engineering},
      {'id': 'BW', 'name': loc.faculty_civil_business_studies},
      {'id': 'EI', 'name': loc.faculty_civil_electrical_engineering},
      {'id': 'MB', 'name': loc.faculty_civil_mechanical_engineering},
      {'id': 'ASG', 'name': loc.faculty_civil_social_and_health_care},
      {'id': 'IM', 'name': loc.faculty_civil_computer_science},
      {'id': 'AL', 'name': loc.faculty_civil_alumni},
      {'id': 'EXT', 'name': loc.faculty_civil_extern}
    ];

    try {
      final uri = Uri.parse('${backendUrl}v1/faculty');

      final transport = ClientTransportConnection.viaSocket(
        await SecureSocket.connect(
          uri.host,
          uri.port,
          supportedProtocols: <String>['h2'],
        ),
      );

      final stream = transport.makeRequest(
        <Header>[
          Header.ascii(':method', 'GET'),
          Header.ascii(':path', uri.path),
          Header.ascii(':scheme', uri.scheme),
          Header.ascii(':authority', uri.host),
        ],
        endStream: true,
      );

      await for (final message in stream.incomingMessages) {
        String statusCode;
        if (message is HeadersStreamMessage) {
          for (final header in message.headers) {
            final name = utf8.decode(header.name);
            if (name == ':status:') {
              statusCode = utf8.decode(header.value);
            }
          }
        } else if (message is DataStreamMessage) {
          // Use [message.bytes] (but respect 'content-encoding' header)
          final content = utf8.decode(message.bytes);

          if (statusCode == '200') {
            final responseData =
                List<Map<dynamic, dynamic>>.from(json.decode(content));

            // Manually parsing the response JSON because otherwise the data
            // types were wrong
            final parsedData = <Map<String, String>>[];
            for (final element in responseData) {
              parsedData.add({
                'id': element['identifier'] as String,
                'name': element['name'] as String
              });
            }

            _faculties = parsedData;
            _faculties.add({'id': 'EXT', 'name': 'Extern'});
          } else {
            // An error occurred, setting _faculties do hardcoded default
            _faculties = defaultFaculties;
          }
        }
      }
      await transport.finish();
    } on Exception {
      // An error occurred, setting _faculties do hardcoded default
      _faculties = defaultFaculties;
    } finally {
      notifyListeners();
    }
  }
}
