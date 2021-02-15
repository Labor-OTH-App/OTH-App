
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UsefulLinksScreen extends StatelessWidget {
  static const routeName = "/useful-links-screen";

  Widget buildListTile(String name, String link) {
    return ListTile(
        leading: Icon(
          Icons.info_outline,
          size: 35.0,
        ),
        title: Text(name),
        onTap: () => launch(link)
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text("NÜTZLICHE LINKS"),
        ),
      body: ListView(
      //itemCount: length,
        children: [
          buildListTile('OTH Portal', 'https://hisinone-studium.oth-regensburg.de/qisserver/pages/cs/sys/portal/hisinoneStartPage.faces?chco=y')
        ],
    ),

    );
  }

}