import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/MensaplanObjects.dart';

class MensaWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Mensaplan"),
      ),
      body: Center(
        child: MensaOverviewScreen(),
      ),
      // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}

class MensaOverviewScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _MensaMensaOverviewScreenState();
  }
}

class _MensaMensaOverviewScreenState extends State<MensaOverviewScreen> {
  Future<List<Canteen>> futureCanteens;
  List<int> canteenIds = [
    314, // Cafeteria Prüfening
    300, // OTH Regensburg abends
    195, // OTH Regensburg
    319, // Cafeteria Sport Regensburg
    316, // Cafeteria Chemie Regensburg
    315, // Cafeteria Philosophie-Theologie Regensburg
    194, // Mensa Uni Regensburg
  ];
  Canteen selectedCanteen;
  String selectedDate;

  Future<List<Food>> fetchFood() async {
    List<Food> foodList = List();
    final responseFood = await http.get(
        'https://openmensa.org/api/v2/canteens/${selectedCanteen.id}/days/$selectedDate/meals');

    if (responseFood.statusCode == 200) {
      for (var food in json.decode(responseFood.body)) {
        foodList.add(Food.fromJson(food));
      }
    } else {
      // If that response was not OK, throw an error.
      throw Exception('Failed to load post');
    }
    return foodList;
  }

  Future<List<Canteen>> fetchPost() async {
    List<Canteen> canteens = List();
    for (var value in canteenIds) {
      final responseCanteen =
      await http.get('https://openmensa.org/api/v2/canteens/$value');
      final responseDates =
      await http.get('https://openmensa.org/api/v2/canteens/$value/days');

      if (responseCanteen.statusCode == 200 &&
          responseDates.statusCode == 200) {
        // If server returns an OK response, parse the JSON.
        CanteenDTO canteenDTO =
        CanteenDTO.fromJson(json.decode(responseCanteen.body));
        List<OpeningDatesDTO> datesDTO = new List();
        for (var dateJson in json.decode(responseDates.body)) {
          OpeningDatesDTO dateDTO = OpeningDatesDTO.fromJson(dateJson);
          if (!dateDTO.closed) {
            // Only add dates where canteen has opened
            datesDTO.add(dateDTO);
          }
        }
        canteens.add(Canteen(
            canteenDTO,
            datesDTO.map((f) {
              return f.date;
            }).toList()));

        selectedCanteen = canteens[0];
        selectedDate = _getFirstDateOrNull();
      } else {
        // If that response was not OK, throw an error.
        throw Exception('Failed to load post');
      }
    }
    return canteens;
  }

  @override
  void initState() {
    super.initState();
    futureCanteens = fetchPost();
  }

  DropdownButton<Canteen> getCanteenDropdown(List<Canteen> canteens) {
    return DropdownButton<Canteen>(
      hint: Text("Ort:"),
      items: canteens.map((c) {
        return new DropdownMenuItem<Canteen>(
          value: c,
          child: new Text(c.name),
        );
      }).toList(),
      onChanged: (Canteen canteen) {
        setState(() {
          selectedCanteen = canteen;
          if (!selectedCanteen.dates.contains(selectedDate)) {
            selectedDate = _getLastDateOrNull();
          }
        });
      },
      value: selectedCanteen,
    );
  }

  DropdownButton<String> getDateDropdown() {
    return DropdownButton<String>(
      hint: Text("Datum:"),
      items: selectedCanteen.dates.map((c) {
        return new DropdownMenuItem<String>(
          value: c,
          child: new Text(formatDate(c)),
        );
      }).toList(),
      onChanged: (String date) {
        setState(() {
          selectedDate = date;
        });
      },
      value: selectedDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Canteen>>(
      future: futureCanteens,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return createOnlineWidget(snapshot.data);
        } else {
          return createOfflineWidget();
        }
      },
    );
  }

  Widget createOfflineWidget() {
    return Text("Lädt...");
  }

  Scaffold createOnlineWidget(List<Canteen> canteens) {
    return Scaffold(
      appBar: AppBar(
        actions: <Widget>[
          Expanded(
            flex: 1,
            child: getCanteenDropdown(canteens),
          ),
          Expanded(
            flex: 1,
            //child: dates,
            child: getDateDropdown(),
          )
        ],
      ),
      body: getFoodList(),
    );
  }

  Widget _buildGroupSeparator(dynamic groupByValue) {
    return Text('$groupByValue');
  }

  String formatDate(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    return DateFormat("E, d.M").format(dateTime);
  }

  Widget getFoodList() {
    List<Group> foodElements = List();
    if (selectedDate != null && selectedCanteen != null) {
      return FutureBuilder<List<Food>>(
        future: fetchFood(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return GroupedListView<Food, String>(
              elements: snapshot.data,
              groupBy: (element) => element.category,
              groupSeparatorBuilder: (element) =>
                  Padding(padding: EdgeInsets.all(16), child: Text(element, style: Theme.of(context).textTheme.subtitle,)),
              itemBuilder: (context, element) =>
                  ListTile(
                    title: Text(element.name),
                    subtitle: Text(element.ingredients.toSet().toString()),
                  ),
            );
          } else {
            return Text("Lädt Essen...");
          }
        },
      );
    } else {
      return Text("Keine Daten verfügbar");
    }
  }

  String _getFirstDateOrNull() {
    List<String> dates = selectedCanteen.dates;
    if(dates.isNotEmpty) {
      return dates.first;
    } else {
      return null;
    }
  }

  String _getLastDateOrNull() {
    List<String> dates = selectedCanteen.dates;
    if(dates.isNotEmpty) {
      return dates.last;
    } else {
      return null;
    }
  }
}

class Group {
  String groupName;
  String value;

  Group(this.groupName, this.value);
}
