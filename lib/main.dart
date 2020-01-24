import 'package:flutter/material.dart';
import 'package:oth_app/screens/mensaplan_screen.dart';
import 'package:oth_app/screens/feed_item_webview_screen.dart';
import 'package:oth_app/screens/rss_feed_screen.dart';
import 'package:oth_app/screens/copyright_screen.dart';
import 'package:oth_app/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import './screens/first_config_screen.dart';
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
            accentColor: Color(0xffF2F2F2),
            canvasColor: Color(0xffE0E0E0),
          ),
          home: HomeScreen(),
          routes: {
            HomeScreen.routeName: (ctx) => HomeScreen(),
            MensaOverviewScreen.routeName: (ctx) => MensaOverviewScreen(),
            FirstConfigScreen.routeName: (ctx) => FirstConfigScreen(),
            CopyrightScreen.routeName: (ctx) => CopyrightScreen(),
            SettingsScreen.routeName: (ctx) => SettingsScreen(),
            RssFeedScreen.routeName: (ctx) => RssFeedScreen(),
            FeedItemWebviewScreen.routeName: (ctx) => FeedItemWebviewScreen(),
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
  Widget _buildNavButton(ImageIcon icon, String text, Function onPressed) {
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
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                text,
                style: TextStyle(color: Colors.black87),
              ),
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
      future:
          Provider.of<Config>(context, listen: false).checkForStoredConfig(),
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
                          ImageIcon(AssetImage("assets/icons/news.png")),
                          "NEWS-FEED",
                          () {
                            Navigator.pushNamed(context, RssFeedScreen.routeName);
                          },
                        ),
                        _buildNavButton(
                          ImageIcon(AssetImage("assets/icons/calendar.png")),
                          "KALENDER",
                          () {
                            /* Todo: Push calendar screen */
                          },
                        ),
                        _buildNavButton(
                          ImageIcon(AssetImage("assets/icons/mensa.png")),
                          "MENSA PLAN",
                          () {
                            Navigator.pushNamed(context, MensaOverviewScreen.routeName);
                          },
                        ),
                      ],
                    ),
                  ),
                  floatingActionButton: FloatingActionButton(
                    child: Icon(Icons.settings, size: 35,),
                    onPressed: () {
                      Navigator.of(context).pushNamed(SettingsScreen.routeName);
                    },
                  ),
                );
        else
          return Scaffold();
      },
    );
  }
}
