import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:oth_app/screens/info/acknowledgements_screen.dart';
import 'package:oth_app/screens/info/copyright_screen.dart';
import 'package:oth_app/screens/info/dsgvo_statement_screen.dart';
import 'package:oth_app/screens/info/useful_links_screen.dart';

class InfoScreen extends StatelessWidget {
  static const routeName = "/info-screen";

  Widget _buildSettingsEntry(String title, Color textColor, Color backgroundColor, Function onPressed) {
    return GestureDetector(
        child: Card(
          child: Center(
            heightFactor: 1.75,
            child: Text(
              title,
              style: TextStyle(color: textColor, fontSize: 20),
            ),
          ),
          color: backgroundColor,
        ),
        onTap: onPressed
    );
  }
  @override
  Widget build(BuildContext context) {
    var boxColor = Theme.of(context).primaryColor;
    var textColor = Theme.of(context).accentColor;

    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text("INFOS"),
        ),
        body: Center(
          child: Container(
            height: MediaQuery.of(context).size.height * 0.85,
            width: MediaQuery.of(context).size.width * 0.9,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                SizedBox(height: 5,),
                _buildSettingsEntry("Nützliche Links", textColor, boxColor, () => Navigator.of(context).pushNamed(UsefulLinksScreen.routeName)),
                SizedBox(height: 10,),
                _buildSettingsEntry("Impressum", textColor, boxColor, () => Navigator.of(context).pushNamed(CopyrightScreen.routeName)),
                SizedBox(height: 10,),
                _buildSettingsEntry("Datenschutzerklärung", textColor, boxColor, () => Navigator.of(context).pushNamed(DsgvoStatementScreen.routeName)),
                SizedBox(height: 10,),
                _buildSettingsEntry("Danksagungen", textColor, boxColor, () => Navigator.of(context).pushNamed(AcknowledgementsScreen.routeName)),
                SizedBox(height: 10,),
              ],
            ),
          ),
        )
    );
  }

}