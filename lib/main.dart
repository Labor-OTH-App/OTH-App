import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:oth_app/providers/event_provider.dart';
import 'package:oth_app/screens/calendar_overview_screen.dart';
import 'package:oth_app/screens/event_detail_screen.dart';
import 'package:provider/provider.dart';
import './widgets/BottomNavigation.dart';
import 'models/event.dart';


// Version 0.1
void main() {
  initializeDateFormatting().then((_) => runApp(OthApp()));
}

class OthApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EventProvider(),),
      ],
      child: MaterialApp(
        title: "OTH App",
        theme: ThemeData(
          primaryColor: Color(0xff474747),
          accentColor: Colors.amber,
        ),
        home: HomeScreen(),
        onGenerateRoute: (settings) {
          final arguments = settings.arguments;
          switch (settings.name) {
            case EventDetailScreen.routeName:
              if (arguments is Event) {
                return MaterialPageRoute(
                  builder: (context) {
                    return EventDetailScreen(
                      event: arguments,
                    );
                  },
                );
              }
              else {
                // TODO: throw error
                return null;
              }
              break;
            default:
              return null;
          }
        },
        routes: {
          CalendarOverviewScreen.routeName: (context) => CalendarOverviewScreen(),
        },
      ),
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
        return CalendarOverviewScreen();
        break;
      case 2:
      // Todo: Load actual studies widget
        return Center(
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 25, horizontal: 0.0),
            child: Text("Studium",
              style: textStyle,
              textAlign: TextAlign.center,
            ),
          ),
        );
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

  Widget buildTitle() {
    // Todo: Update returns to reflect actual text when starting to use the actual widgets
    switch (_navigationIndex) {
      case 0:
        return Text("News");
        break;
      case 1:
        return Text("Kalender");
        break;
      case 2:
        return Text("Studium");
        break;
      case 3:
        return Text("Einstellungen");
        break;
      default:
        return Text("News");
        break;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _navigationIndex == 1 ? null : AppBar(
        title: buildTitle(),
      ),
      body: buildContent(),
      bottomNavigationBar: BottomNavigation(this.updateIndex),
//      floatingActionButton: FloatingActionButton(
//        child: Icon(Icons.add),
//        onPressed: () {
//          Navigator.of(context).pushNamed(EventDetailScreen.routeName);
//        },
//      ),
    );
  }
}
