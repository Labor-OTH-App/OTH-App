import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/screens/election/election_informations_screen.dart';

class ElectionInformationHelper {
  static ElectionInfo electionInfo;

  static Future<String> getTextFor(ElectionType electionUnit) async {
    try {
      const apiUrl = APIConfig.PROD_API_URL + APIConfig.API_VERSION_PATH;
      final response = await http.Client().get(
          Uri.parse(apiUrl + APIConfig.ELECTION_INFO_API),
          headers: <String, String>{'Content-Type': 'application/json'});
      //body: json.encode(payload));
      if (response.statusCode == 200) {
        electionInfo =
            ElectionInfo.fromJson(json.decode(utf8.decode(response.bodyBytes)));
        //success - do nothing
      } else {
        //print(response.body);
        throw Exception('ConnectionFailed');
      }

      switch (electionUnit) {
        case ElectionType.senate:
          return electionInfo.whatToVoteSenat;
        case ElectionType.convention:
          return electionInfo.whatToVoteKonvent;
        case ElectionType.faculty_council:
          return electionInfo.whatToVoteFaculty;
        default:
          throw Exception('Unknown electionUnit: $electionUnit');
      }
    } catch (error, stacktrace) {
      AppLogger.e(
          "Error while getting text for election unit.", error, stacktrace);
      return Future.error(error);
    }
  }

  /// Returns true if election in time range to provided date
  static bool isElectionInTime(ElectionInfo electionInfo, DateTime date) =>
      electionInfo.startShowElectionInfo.isBefore(date) &&
      electionInfo.endShowElectionInfo.isAfter(date);
}
