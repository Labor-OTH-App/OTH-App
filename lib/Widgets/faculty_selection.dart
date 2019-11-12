import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/config.dart';


class FacultySelection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var config = Provider.of<Config>(context);
    config.loadFaculties();

    var deviceHeight = MediaQuery.of(context).size.height;

    return Container(
      height: deviceHeight * 0.6,
      child: Column(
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
          DropdownButton<String>(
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
        ],
      ),
    );
  }
}
