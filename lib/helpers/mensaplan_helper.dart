import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:oth_app/models/MensaplanObjects.dart';

class MensaplanHelper {
  final List<int> _canteenIds = [
    314, // Cafeteria Prüfening
    300, // OTH Regensburg abends
    195, // OTH Regensburg
    319, // Cafeteria Sport Regensburg
    316, // Cafeteria Chemie Regensburg
    315, // Cafeteria Philosophie-Theologie Regensburg
    194, // Mensa Uni Regensburg
  ];
  Canteen _firstCanteen;

  Future<List<Canteen>> fetchCanteens() async {
    List<Canteen> canteens = List();
    for (var canteenId in _canteenIds) {
      final responseCanteen = await _fetchCanteenInfo(canteenId);
      final responseDates = await _fetchOpeningDates(canteenId);

      if (responseCanteen.statusCode == 200) {
        if (responseDates.statusCode == 200) {
          CanteenDTO canteenDTO =
          CanteenDTO.fromJson(json.decode(responseCanteen.body));

          List<OpeningDatesDTO> datesDTO = new List();
          for (var dateJson in json.decode(responseDates.body)) {
            OpeningDatesDTO dateDTO = OpeningDatesDTO.fromJson(dateJson);
            if (!dateDTO.closed) {
              datesDTO.add(dateDTO);
            }
          }

          canteens.add(Canteen(
              canteenDTO,
              datesDTO.map((f) {
                return f.date;
              }).toList()));
        } else {
          throw Exception('Failed to load dates data. Reason: ' +
              responseDates.reasonPhrase);
        }
      } else {
        throw Exception('Failed to load canteen data. Reason: ' +
            responseCanteen.reasonPhrase);
      }
    }
    _firstCanteen = canteens[0];
    return canteens;
  }

  Canteen getFirstCanteen() {
    return _firstCanteen;
  }

  Future<List<Food>> fetchFood(int canteenId, String date) async {
    List<Food> foodList = List();
    final responseFood = await _fetchFood(canteenId, date);
    if (responseFood.statusCode == 200) {
      for (var food in json.decode(responseFood.body)) {
        foodList.add(Food.fromJson(food));
      }
    } else {
      throw Exception(
          'Failed to load food. Reason: ' + responseFood.reasonPhrase);
    }
    return foodList;
  }

  Future<http.Response> _fetchCanteenInfo(int canteenId) {
    return http.get("https://openmensa.org/api/v2/canteens/$canteenId");
  }

  Future<http.Response> _fetchOpeningDates(int canteenId) {
    return http.get("https://openmensa.org/api/v2/canteens/$canteenId/days");
  }

  Future<http.Response> _fetchFood(int canteenId, String date) {
    return http.get(
        "https://openmensa.org/api/v2/canteens/$canteenId/days/$date/meals");
  }
}
