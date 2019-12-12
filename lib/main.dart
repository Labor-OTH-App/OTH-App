import 'package:flutter/material.dart';
import 'package:oth_app/screens/mensaplan.dart';
import './widgets/BottomNavigation.dart';


// Version 0.1
void main() => runApp(OthApp());

class OthApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "OTH App",
      theme: ThemeData(
        primaryColor: Color(0xff474747),
        accentColor: Colors.amber,
      ),
      home: HomeScreen(),
      routes: {

      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _navigationIndex = 0;

  void updateIndex(int index) {
    setState(() {
      _navigationIndex = index;
    });
  }

  Widget buildContent() {
    // Todo: Remove temporary text style when using the actual widgets
    var textStyle = TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor
    );

    switch (_navigationIndex) {
      case 0:
        // Todo: Load actual news feed widget
        return Center(
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 25, horizontal: 0.0),
            child: Text("News Feed",
              style: textStyle,
              textAlign: TextAlign.center,
            ),
          ),
        );
        break;
      case 1:
        // Todo: Load actual calendar widget
        return Center(
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 25, horizontal: 0.0),
            child: Text("Kalender",
              style: textStyle,
              textAlign: TextAlign.center,
            ),
          ),
        );
        break;
      case 2:
        // Todo: Load actual studies widget
        return MensaOverviewScreen();
        /*return Center(
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 25, horizontal: 0.0),
            child: Text("Studium",
              style: textStyle,
              textAlign: TextAlign.center,
            ),
          ),
        );*/
        break;
      case 3:
        // Todo: Load actual settings widget
        return Center(
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 25, horizontal: 0.0),
            child: Text("Einstellungen",
              style: textStyle,
              textAlign: TextAlign.center,
            ),
          ),
        );
        break;
      default:
        // Todo: Load actual news widget (as default)
        return Container(child: Text("News feed"),);
        break;
    }
  }

  String buildText() {
    // Todo: Update returns to reflect actual text when starting to use the actual widgets
    switch (_navigationIndex) {
      case 0:
        return "News";
        break;
      case 1:
        return "Kalender";
        break;
      case 2:
        return "Studium";
        break;
      case 3:
        return "Einstellungen";
        break;
      default:
        return "News";
        break;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(buildText(),),
      ),
      body: buildContent(),
      bottomNavigationBar: BottomNavigation(this.updateIndex),
    );
  }
}
