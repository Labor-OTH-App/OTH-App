import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:oth_app/models/mensaplan_objects.dart';

class MensaplanHelper {
  final List<CanteenDTO> _canteenListDTO = [
    CanteenDTO(id: 195, name: 'Mensa OTH Regensburg'),
    CanteenDTO(id: 300, name: 'Abendsmensa OTH Regensburg'),
    CanteenDTO(id: 314, name: 'Cafeteria Prüfening Regensburg'),
    CanteenDTO(id: 194, name: 'Mensa UNI Regensburg'),
    CanteenDTO(id: 316, name: 'Cafeteria Chemie Regensburg'),
    CanteenDTO(id: 315, name: 'Cafeteria Philosophie-Theologie Regensburg'),
    CanteenDTO(id: 319, name: 'Cafeteria Sport Regensburg')
  ];
  Canteen _firstCanteen;
  List<DateTime> _openingDates = new List();

  List<DateTime> getOpeningDates() {
    return _openingDates;
  }

  Future<List<Canteen>> fetchCanteens() async {
    var start = DateTime.now();
    List<Canteen> canteens = List();
    for (var canteenDTO in _canteenListDTO) {
      canteens.add(Canteen(canteenDTO, getDatesForCurrentAndNextWeek()));
    }

    _firstCanteen = canteens[0];
    print('fetchCanteens(): ' +
        (DateTime.now().difference(start).inMilliseconds).toString());
    return canteens;
  }

  Canteen getFirstCanteen() {
    return _firstCanteen;
  }

  Future<List<Food>> fetchFood(int canteenId, OpeningDate date) async {
    var start = DateTime.now();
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
      return List();
    }
    print('fetchFood(): ' +
        (DateTime.now().difference(start).inMilliseconds).toString());
    return foodList;
  }

  List<OpeningDate> getDatesForCurrentAndNextWeek() {
    List<DateTime> dateList = [];
    DateTime currentDate = DateTime.now();
    if (currentDate.weekday != DateTime.sunday) {
      dateList.add(currentDate);
    }
    currentDate = currentDate.add(Duration(days: 1));

    // Add days of current week
    while (currentDate.weekday != DateTime.monday) {
      if (currentDate.weekday != DateTime.sunday) {
        dateList.add(currentDate);
      }
      currentDate = currentDate.add(Duration(days: 1));
    }

    // Add days of next week
    while (currentDate.weekday != DateTime.sunday) {
      dateList.add(currentDate);
      currentDate = currentDate.add(Duration(days: 1));
    }

    var formattedDates = dateList
        .map((dateTime) => new DateFormat("yyyy-MM-dd", null).format(dateTime))
        .toList();
    var openingDates = formattedDates
        .map((formattedDate) => new OpeningDate(formattedDate, false))
        .toList();
    return openingDates;
  }

  Future<http.Response> _fetchFood(int canteenId, String date) {
    return http.get(
        "https://openmensa.org/api/v2/canteens/$canteenId/days/$date/meals");
  }
}
