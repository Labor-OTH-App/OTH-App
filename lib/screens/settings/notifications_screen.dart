import 'package:flutter/material.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsScreen extends StatefulWidget {
  static const routeName = "/notifications-screen";

  @override
  NotificationsState createState() => NotificationsState();
}

class NotificationsState extends State {
  bool checkBoxValueNews = true;
  bool checkBoxValueJobs = true;

  @override
  void initState() {
    super.initState();
    //loadNotificationValues();
  }

  void loadNotificationValues() async {
    //checkBoxValueJobs = await getNotificationValueJobs();
    //checkBoxValueNews = await getNotificationValueNews();
    setState(() {});
    print('notification values loaded');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Benachrichtigungen"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Consumer<Config>(
                  builder: (ctx, config, _) => CheckboxListTile(
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text('Neuigkeiten'),
                        value: config.isNotificationNews(),
                        activeColor: Colors.grey,
                        checkColor: Colors.white,
                        onChanged: (bool value) {
                          config.setNotificationValueNews(value);
                          setState(() {});
                        },
                      )),
              Consumer<Config>(
                  builder: (ctx, config, _) => CheckboxListTile(
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text('Jobbörse'),
                        value: config.isNotificationJobs(),
                        activeColor: Colors.grey,
                        checkColor: Colors.white,
                        onChanged: (bool value) {
                          config.setNotificationValueJobs(value);
                          setState(() {});
                        },
                      ))
            ],
          ),
        ),
      ),
    );
  }
}
