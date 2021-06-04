import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/services/base_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:oth_app/models/election_info.dart';
import 'dart:async';

class ElectionInformationsHelper {

  BaseService _baseService = BaseService();
  static ElectionInfo electionInfo;

  static Future<String> getTextFor(String electionUnit) async {

    try {
      Map<String, dynamic> payload = {};

      final apiUrl = APIConfig.PROD_API_URL + APIConfig.API_VERSION_PATH;
      final response =
          await http.Client().get(apiUrl + APIConfig.ELECTION_INFO_API,
          headers: <String, String>{
            'Content-Type': 'application/json'
          });
          //body: json.encode(payload));
      if(response.statusCode == 200) {
        electionInfo = ElectionInfo.fromJson(jsonDecode(response.body));
        //success - do nothing
      }
      else{
        //print(response.body);
        throw Exception('ConnectionFailed');
      }

    switch (electionUnit) {
      case "Senat":
        return electionInfo.whatToVoteSenat;
      case "Konvent":
        return electionInfo.whatToVoteKonvent;
      case "Fakultätsrat":
        return electionInfo.whatToVoteFaculty;

    }

    } catch (error) {
      //_showSendingResponseDialog(context,
         // "Fehler beim Senden des Feedbacks! Bitte später noch einmal versuchen.");
      print(error.toString());
      return Future.error(error);
    }
  }

  //static W

}
