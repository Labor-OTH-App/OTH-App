import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import './screens/first_config_screen.dart';
import './widgets/BottomNavigation.dart';
import './providers/config.dart';

// Version 0.1
void main() => runApp(OthApp());

class OthApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: Config(),
      child: MaterialApp(
          title: "OTH App",
          theme: ThemeData(
            primaryColor: Colors.black,
            accentColor: Color(0xffC3C3C3),
          ),
          home: HomeScreen(),
          routes: {
            HomeScreen.routeName: (ctx) => HomeScreen(),
          },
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
    // FutureBuilder is used because there has to be checked asynchronously whether
    // there is already configuration stored on the device (with shared_preferences)
    return FutureBuilder(
      future: Provider.of<Config>(context, listen: false).checkForStoredConfig(),
      builder: (ctx, configResultSnapshot) {
        if (configResultSnapshot.connectionState == ConnectionState.done)
          return !configResultSnapshot.data
            ? FirstConfigScreen()
            : Scaffold(
                appBar: AppBar(
                  title: Text("OTH App"),
                ),
                body: Center(
                  child: Container(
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
                ),
                bottomNavigationBar: BottomNavigation(),
              );
        else
          return Scaffold();
      },
    );
  }
}
