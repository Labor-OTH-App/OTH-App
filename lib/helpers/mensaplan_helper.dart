import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:oth_app/models/mensaplan_objects.dart';

class MensaplanHelper {
  final List<int> _canteenIds = [
    195, // OTH Regensburg
    300, // OTH Regensburg abends
    314, // Cafeteria Prüfening
    194, // Mensa Uni Regensburg
    316, // Cafeteria Chemie Regensburg
    315, // Cafeteria Philosophie-Theologie Regensburg
    319, // Cafeteria Sport Regensburg
  ];
  Canteen _firstCanteen;
  List<DateTime> _openingDates = new List();

  List<DateTime> getOpeningDates() {
    return _openingDates;
  }

  Future<List<Canteen>> fetchCanteens() async {
    List<Canteen> canteens = List();
    for (var canteenId in _canteenIds) {
      final responseCanteen = await _fetchCanteenInfo(canteenId);
      final responseDates = await _fetchOpeningDates(canteenId);

      if (responseCanteen.statusCode == 200) {
        if (responseDates.statusCode == 200) {
          CanteenDTO canteenDTO =
              CanteenDTO.fromJson(json.decode(responseCanteen.body));

          List<OpeningDate> dates = new List();
          for (var dateJson in json.decode(responseDates.body)) {
            OpeningDate date = OpeningDate.fromJson(dateJson);

            var dateTime = DateTime.parse(date.date);
            if (!_openingDates.contains(dateTime)) {
              _openingDates.add(dateTime);
            }
            dates.add(date);
          }

          canteens.add(Canteen(canteenDTO, dates));
        } else {
          throw Exception('Failed to load dates : ' +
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

  Future<List<Food>> fetchFood(int canteenId, OpeningDate date) async {
    List<Food> foodList = List();
    if (date.closed) {
      return foodList;
    }
    final responseFood = await _fetchFood(canteenId, date.date);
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
