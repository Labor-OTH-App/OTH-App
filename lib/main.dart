import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:oth_app/providers/event_provider.dart';
import 'package:oth_app/screens/calendar_overview_screen.dart';
import 'package:oth_app/screens/event_detail_screen.dart';
import './screens/first_config_screen.dart';
import './providers/config.dart';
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
        ChangeNotifierProvider(create: (_) => Config(),),
        ChangeNotifierProvider(create: (_) => EventProvider(),),
      ],
      child: MaterialApp(
        title: "OTH App",
        theme: ThemeData(
          primaryColor: Colors.black,
          accentColor: Color(0xffF2F2F2),
          canvasColor: Color(0xffE0E0E0),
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
          HomeScreen.routeName: (ctx) => HomeScreen(),
          CalendarOverviewScreen.routeName: (ctx) => CalendarOverviewScreen(),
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

  Widget _buildNavButton(Icon icon, String text, Function onPressed) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: <Widget>[
          Container(
            margin: EdgeInsets.only(bottom: 5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).accentColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  offset: new Offset(0.0, 5.0),
                  blurRadius: 5.0,
                ),
              ],
            ),
            height: 100,
            width: 100,
            child: IconButton(
              iconSize: 65,
              color: Theme.of(context).primaryColor,
              icon: icon,
              onPressed: onPressed,
            ),
          ),
          Card(
            elevation: 4,
            color: Theme.of(context).accentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25)
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(text, style: TextStyle(color: Colors.black87),),
            ),
          ),
        ],
      ),
    );
  }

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
                centerTitle: true,
                title: Text("OTH App"),
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    _buildNavButton(
                      Icon(Icons.rss_feed),
                      "NEWS-FEED",
                      () { /* Todo: Push Newsfeed screen */ },
                    ),
                    _buildNavButton(
                      Icon(Icons.perm_contact_calendar),
                      "KALENDER",
                      () { /* Todo: Push calendar screen */ },
                    ),
                    _buildNavButton(
                      Icon(Icons.fastfood),
                      "MENSA PLAN",
                      () { /* Todo: Push mensa plan screen */ },
                    ),
                  ],
                ),
              ),
              floatingActionButton: FloatingActionButton(
                child: Icon(Icons.settings, size: 35,),
                onPressed: () {
                  // Todo: Add pushing the settings screen
                },
              ),
            );
        else
          return Scaffold();
      },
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
