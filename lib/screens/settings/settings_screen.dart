import 'package:flutter/material.dart';
import 'package:oth_app/widgets/faculty_selection.dart';
import 'package:oth_app/screens/settings/notifications_screen.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/widgets/faculty_selection_dialog.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  static const routeName = "/settings-screen";

  Widget _buildSettingsEntry(String title, Color textColor,
      Color backgroundColor, Function onPressed) {
    return Container(
      child: Semantics(
        label: title,
        child: Card(
          elevation: 4,
          child: MaterialButton(
            minWidth: double.infinity,
            height: 48,
            onPressed: onPressed,
            color: backgroundColor,
            textColor: textColor,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
          ),
        ),
      ),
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
                SizedBox(
                  height: 5,
                ),
                _buildSettingsEntry(
                    "Fakultätsauswahl",
                    textColor,
                    boxColor,
                    () => showDialog(
                        context: context,
                        builder: (context) {
                          return FacultySelectionDialog();
                        })),
                SizedBox(
                  height: 10,
                ),
                _buildSettingsEntry(
                    "Benachrichtigungen",
                    textColor,
                    boxColor,
                    () => Navigator.of(context)
                        .pushNamed(NotificationsScreen.routeName)),
              ],
            ),
          ),
        ));
  }
}
