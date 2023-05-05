import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/screens/settings/languages_screen.dart';
import 'package:oth_app/screens/settings/notifications_screen.dart';
import 'package:oth_app/widgets/color_selection_dialog.dart';
import 'package:oth_app/widgets/faculty_selection_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key key}) : super(key: key);

  static const routeName = '/settings-screen';

  Widget _buildSettingsEntry(
    String title,
    Color textColor,
    Color backgroundColor,
    Function onPressed,
  ) =>
      Semantics(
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

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final boxColor = Theme.of(context).primaryColor;
    final textColor = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.settings_title.toUpperCase()),
      ),
      body: Center(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          width: MediaQuery.of(context).size.width * 0.9,
          child: Column(
            children: <Widget>[
              const SizedBox(height: 5),
              _buildSettingsEntry(
                loc.settings_faculty_selection,
                textColor,
                boxColor,
                () async => showDialog(
                  context: context,
                  builder: (context) => const FacultySelectionDialog(),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              _buildSettingsEntry(
                loc.settings_notifications,
                textColor,
                boxColor,
                () async => Navigator.of(context)
                    .pushNamed(NotificationsScreen.routeName),
              ),
              const SizedBox(
                height: 10,
              ),
              _buildSettingsEntry(
                loc.settings_language_settings,
                textColor,
                boxColor,
                () async =>
                    Navigator.of(context).pushNamed(LanguagesScreen.routeName),
              ),
              const SizedBox(
                height: 10,
              ),
              _buildSettingsEntry(
                loc.color_change,
                textColor,
                boxColor,
                () async => showDialog(
                  context: context,
                  builder: (context) {
                    return const ColorSelectionDialog();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
