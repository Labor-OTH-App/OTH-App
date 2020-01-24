import 'package:flutter/material.dart';
import 'package:oth_app/screens/copyright_screen.dart';
import 'package:oth_app/screens/first_config_screen.dart';


class SettingsScreen extends StatelessWidget {
  static const routeName = "/settings-screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Einstellungen"),
      ),
      body: Center(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.85,
          width: MediaQuery.of(context).size.width * 0.9,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(height: 5,),
              GestureDetector(
                child: Card(
                  child: Center(
                    heightFactor: 1.75,
                    child: Text(
                      "Fakultätswahl",
                      style: TextStyle(color: Theme.of(context).accentColor, fontSize: 20),
                    ),
                  ),
                  color: Theme.of(context).primaryColor,
                ),
                onTap: () {
                  Navigator.of(context).push( MaterialPageRoute(builder: (context) => FirstConfigScreen(redo: true)) );
                }
              ),
              SizedBox(height: 10,),
              GestureDetector(
                child: Card(
                  child: Center(
                    heightFactor: 1.75,
                    child: Text(
                      "Impressum",
                      style: TextStyle(color: Theme.of(context).accentColor, fontSize: 20),
                    ),
                  ),
                  color: Theme.of(context).primaryColor,
                ),
                onTap: () => Navigator.of(context).pushNamed(CopyrightScreen.routeName),
              ),
            ],
          ),
        ),
      )
    );
  }
}
