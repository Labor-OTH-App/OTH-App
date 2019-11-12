import 'package:flutter/material.dart';
import 'package:oth_app/Widgets/NavigationMenu.dart';

import './screens/first_config_screen.dart';

// Version 0.1
void main() => runApp(OthApp());

class OthApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "OTH App",
      theme: ThemeData(
        primaryColor: Color(0xff474747),
      ),
      home: FirstConfigScreen(),
      routes: {
        "/homescreen": (ctx) => HomeScreen(),
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("OTH App"),
      ),
      body: Center(
        child: Column(
          children: <Widget>[
            NavigationMenu(),
            Container(
              margin: EdgeInsets.symmetric(vertical: 25, horizontal: 0.0),
              child: Text("Welcome to OTH App!",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
