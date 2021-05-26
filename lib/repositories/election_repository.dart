import 'dart:convert';

import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/services/election_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ElectionRepository {
  ElectionService _electionService;
  SharedPreferences _prefs;

  static const String ELECTION_INFO = "ELECTION_INFO";

  ElectionRepository._() {
    _electionService = ElectionService();
  }

  static final ElectionRepository instance = ElectionRepository._();

  // gets and stores election info
  Future<ElectionInfo> getElectionInfo() async {
    if (_prefs == null) _prefs = await SharedPreferences.getInstance();
    // clear election info so if app gets started the value isn't outdated if api call fails
    _prefs.remove(ELECTION_INFO);

    ElectionInfo electionInfo = await _electionService.getElectionInfo();
    // encode electionInfo to JSON
    _prefs.setString(ELECTION_INFO, jsonEncode(electionInfo.toMap()));
    return electionInfo;
  }

  // get stored election info
  Future<ElectionInfo> getStoredElectionInfo() async {
    if (_prefs == null) _prefs = await SharedPreferences.getInstance();

    Map<String, dynamic> map = jsonDecode(_prefs.get(ELECTION_INFO));
    return ElectionInfo.fromJson(map);
  }
}
