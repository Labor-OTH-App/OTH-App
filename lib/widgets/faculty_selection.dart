import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/config.dart';


class FacultySelection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var config = Provider.of<Config>(context, listen: false);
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
            builder: (ctx, config, _) => config.faculties.isEmpty
              ? Column(children: <Widget>[CircularProgressIndicator(), SizedBox(height: 10), Text("Lade Fakultäten..", style: TextStyle(fontSize: 18))],)
              : DropdownButton<String>(
                isExpanded: true,
                elevation: 3,
                hint: Text("Wähle deine Fakultät"),
                items: config.faculties.map((faculty) {
                  return DropdownMenuItem<String>(
                    value: faculty["id"],
                    child: Text(faculty["name"], overflow: TextOverflow.ellipsis,),
                  );
                }).toList(),
                onChanged: (value) {
                  config.setSelectedFaculty(value);
                },
                value: config.getSelectedFaculty(),
                style: TextStyle(fontSize: 15, color: Colors.black),
              ),
          )
        ],
    );
  }
}
