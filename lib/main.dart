import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import './screens/first_config_screen.dart';
import './Widgets/NavigationMenu.dart';
import './providers/config.dart';

// Version 0.1
void main() => runApp(OthApp());

class OthApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: Config(),
      child: Consumer<Config>(
        builder: (ctx, config, _) => MaterialApp(
          title: "OTH App",
          theme: ThemeData(
            primaryColor: Color(0xff474747),
          ),
          home: config.alreadyConfigured
            ? HomeScreen()
            : FutureBuilder(
              future: config.checkForStoredConfig(),
              builder: (ctx, configResultSnapshot) => FirstConfigScreen(),
          ),
          routes: {
            HomeScreen.routeName: (ctx) => HomeScreen(),
          },
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  static const routeName = "/home-screen";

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
