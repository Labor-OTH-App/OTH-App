import 'package:flutter/material.dart';


class FirstConfigScreen extends StatefulWidget {
  @override
  _FirstConfigScreenState createState() => _FirstConfigScreenState();
}

class _FirstConfigScreenState extends State<FirstConfigScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: EdgeInsets.only(top: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            Card(
              elevation: 3,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 25, horizontal: 40),
                child: Text(
                  "Welcome to\nOTH App!",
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
              items: ['Informatik/Mathematik', 'Betriebswirtschaft', 'Mikrosystemtechnik',].map((value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (_) {},
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                RaisedButton(
                  child: Text("Überspringen"),
                  onPressed: () {},
                  color: Colors.white,
                ),
                SizedBox(width: 10),
                RaisedButton(
                  child: Text("Bestätigen"),
                  onPressed: () {},
                  color: Colors.white,
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
