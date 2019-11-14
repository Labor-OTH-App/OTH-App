import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/config.dart';


class FacultySelection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var config = Provider.of<Config>(context, listen: false);

    // Todo: Move somewhere else, since that has to make an http request later
    // and will thus call notify listeners, which would call an infinite loop
    config.loadFaculties();

    return Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          Card(
            elevation: 3,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 25, horizontal: 40),
              child: Text(
                "Willkommen zur\nOTH App!",
                style: TextStyle(fontSize: 35),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Center(
            child: Text(
              "Konfiguriere bitte\nim Folgenden die App",
              style: TextStyle(fontSize: 25),
              textAlign: TextAlign.center,
            ),
          ),
          Consumer<Config>(
            builder: (ctx, config, _) => DropdownButton<String>(
              elevation: 3,
              hint: Text("Wähle deine Fakultät"),
              items: config.faculties.map((value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                config.setSelectedFaculty(value);
              },
              value: config.getSelectedFaculty(),
              style: TextStyle(fontSize: 20, color: Colors.black),
            ),
          )
        ],
    );
  }
}
