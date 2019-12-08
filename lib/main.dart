import 'package:flutter/material.dart';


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

  Widget _buildNavButton(Icon icon, String text) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: <Widget>[
          Container(
            margin: EdgeInsets.only(bottom: 5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).accentColor,
            ),
            height: 100,
            width: 100,
            child: IconButton(
              iconSize: 65,
              color: Theme.of(context).primaryColor,
              icon: icon,
              onPressed: () {},
            ),
          ),
          Card(
            elevation: 2,
            color: Theme.of(context).accentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(23)
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 13),
              child: Text(text),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("OTH App"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _buildNavButton(Icon(Icons.rss_feed), "NEWS-FEED"),
            _buildNavButton(Icon(Icons.perm_contact_calendar), "KALENDER"),
            _buildNavButton(Icon(Icons.fastfood), "MENSA PLAN"),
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
  }
}
