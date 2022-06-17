import 'package:flutter/material.dart';
import 'package:oth_app/screens/settings/languages_screen.dart';
import 'package:oth_app/screens/settings/notifications_screen.dart';
import 'package:oth_app/widgets/faculty_selection_dialog.dart';
import 'package:provider/provider.dart';

import '../../services/languages_service.dart';

class SettingsScreen extends StatelessWidget {
  static const routeName = "/settings-screen";

  const SettingsScreen({Key key}) : super(key: key);

  Widget _buildSettingsEntry(String title, Color textColor,
      Color backgroundColor, Function onPressed) {
    return Semantics(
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
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var boxColor = Theme.of(context).primaryColor;
    var textColor = Theme.of(context).colorScheme.secondary;

    return Scaffold(
        appBar: AppBar(
          title: Provider.of<LanguagesService>(context).isGermanOn ? const Text("Einstellungen"): const Text("Settings"),
        ),
        body: Center(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.85,
            width: MediaQuery.of(context).size.width * 0.9,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 5,
                ),
                _buildSettingsEntry(
                    Provider.of<LanguagesService>(context).isGermanOn ? "Fakultätsauswahl": "Faculty Selection",
                    textColor,
                    boxColor,
                    () => showDialog(
                        context: context,
                        builder: (context) {
                          return const FacultySelectionDialog();
                        })),
                const SizedBox(
                  height: 10,
                ),
                _buildSettingsEntry(
                    Provider.of<LanguagesService>(context).isGermanOn ? "Benachrichtigungen": "Notifications",
                    textColor,
                    boxColor,
                    () => Navigator.of(context)
                        .pushNamed(NotificationsScreen.routeName)),const SizedBox(
                  height: 10,
                ),
                _buildSettingsEntry(
                    Provider.of<LanguagesService>(context).isGermanOn ? "Spracheinstellungen": "Language settings",
                    textColor,
                    boxColor,
                        () => Navigator.of(context)
                        .pushNamed(LanguagesScreen.routeName)),

              ],
            ),
          ),
        ));
  }
}
