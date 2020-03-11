import 'package:flutter/material.dart';
<<<<<<< HEAD:lib/screens/settings/settings_screen.dart
import 'package:oth_app/screens/settings/acknowledgements_screen.dart';
import 'package:oth_app/screens/settings/copyright_screen.dart';
import 'package:oth_app/screens/first_config_screen.dart';
=======
import 'package:oth_app/screens/acknowledgements_screen.dart';
import 'package:oth_app/screens/copyright_screen.dart';
import 'package:oth_app/screens/dsgvo_statement_screen.dart';
import 'package:oth_app/widgets/faculty_selection.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';
>>>>>>> Settings_Fixes:lib/screens/settings_screen.dart


class SettingsScreen extends StatelessWidget {
  static const routeName = "/settings-screen";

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

  void _showRedoFacultyDialog(BuildContext context) {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Wähle deine Fakultät"),
            content: FacultySelection(),
            actions: <Widget>[
              Consumer<Config>(
                builder: (ctx, config, _) => FlatButton(
                  child: Text("Ok"),
                  onPressed: () {
                    config.storeConfigData();
                    Navigator.of(context).pop();
                  },
                ),
              )
            ],
          );
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    var boxColor = Theme.of(context).primaryColor;
    var textColor = Theme.of(context).accentColor;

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
              SizedBox(height: 5,),
              _buildSettingsEntry("Fakultätsauswahl", textColor, boxColor,  () => _showRedoFacultyDialog(context)),
              SizedBox(height: 10,),
              _buildSettingsEntry("Impressum", textColor, boxColor, () => Navigator.of(context).pushNamed(CopyrightScreen.routeName)),
              SizedBox(height: 10,),
              _buildSettingsEntry("Datenschutzerklärung", textColor, boxColor, () => Navigator.of(context).pushNamed(DsgvoStatementScreen.routeName)),
              SizedBox(height: 10,),
              _buildSettingsEntry("Danksagungen", textColor, boxColor, () => Navigator.of(context).pushNamed(AcknowledgementsScreen.routeName)),
            ],
          ),
        ),
      )
    );
  }
}
