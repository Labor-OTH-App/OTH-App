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
              ListTile(
                title: Text("Fakultätswahl"),
                trailing: Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pushReplacementNamed(FirstConfigScreen.routeName),
              ),
              Divider(color: Colors.black26,),
              ListTile(
                title: Text("Impressum"),
                trailing: Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).pushNamed(CopyrightScreen.routeName),
              ),
              Divider(color: Colors.black26,),
              ListTile(
                title: Text("Lizenzen"),
                trailing: Icon(Icons.chevron_right),
                onTap: () => showLicensePage(context: context, applicationName: "OTH App", applicationVersion: "1.0"),
              ),
            ],
          ),
        ),
      )
    );
  }
}
