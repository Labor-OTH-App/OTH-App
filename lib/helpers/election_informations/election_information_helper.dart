import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/election/election_info.dart';

class ElectionInformationHelper {
  static ElectionInfo electionInfo;

  static Future<String> getTextFor(String electionUnit) async {
    try {
      const apiUrl = APIConfig.prodApiUrl + APIConfig.apiVersionPath;
      final response = await http.Client().get(
          Uri.parse(apiUrl + APIConfig.electionInfoApi),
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
        case 'Senat':
          return electionInfo.whatToVoteSenat;
        case 'Konvent':
          return electionInfo.whatToVoteKonvent;
        case 'Fakultätsrat':
          return electionInfo.whatToVoteFaculty;
        default:
          throw Exception('Unknown electionUnit: $electionUnit');
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
          'Error while getting text for election unit.', error, stacktrace);
      return Future.error(error);
    }
  }

  /// Returns true if election in time range to provided date
  static bool isElectionInTime(ElectionInfo electionInfo, DateTime date) =>
      electionInfo.startShowElectionInfo.isBefore(date) &&
      electionInfo.endShowElectionInfo.isAfter(date);
}
