import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class HelpScreen extends StatelessWidget {
  static const routeName = "/help-screen";

  const HelpScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.help_title),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Hier erfährst du wie du die App optimal benutzen kannst und es werden häufig gestellte Fragen beantwortet.',
                style: TextStyle(fontSize: 16),
              ),
              _buildHelpEntry(
                'Fahrpläne',
                'Sobald du deinen Standort ausgewählt hast werden '
                    'dir die nächsten abgehenden Busse angezeigt. Dabei'
                    ' ist "OTH-Regensburg" die Haltestelle an der Universitätsstraße'
                    ' und "Techcampus / OTH" ist an der Galgenbergstraße. "Prüfening"'
                    ' ist im Westen von Regensburg und "Universität Regensburg" ist'
                    ' nördlich der OTH an der Universitätsstraße.',
              ),
              _buildHelpEntry(
                'Kalender',
                'Hier findest du alle öffentlichen Termine der OTH Regensburg.',
              ),
              _buildHelpEntry(
                'Mensaplan',
                'Hier findest du die aktuellen Gerichte in der Mensa/Cafeteria der OTH Regensburg und der Universität Regensburg.',
              ),
              _buildHelpEntry(
                'Jobbörse',
                'Offene Stellen in und außerhalb Regensburgs.',
              ),
              _buildHelpEntry(
                'Neuigkeiten',
                'Hier siehst du Neuigkeiten von deiner Fakultät.',
              ),
              _buildHelpEntry(
                'Lernraumsuche',
                'Hier findest du eine Übersicht über aktuell (freie) Räume der OTH Regensburg.',
              ),
              _buildHelpEntry(
                'Stundenplan',
                'Hier kannst du einen eigenen Stundenplan erstellen - die Daten sind jedoch nur lokal in der App gespeichert. Wenn du die OTH-App deinstalliert sind auch die Daten verloren.',
              ),
              _buildHelpEntry(
                'Nützliche Links',
                'Hier findest du nützliche Links rund um die Organisation deines Studiums.',
              ),
              _buildHelpEntry(
                'Campus Navigation',
                'Hier kannst du zwischen den Räumen der Universität Regensburg oder OTH Regensburg navigieren.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelpEntry(String title, String description) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          description,
          style: const TextStyle(fontSize: 16),
        )
      ],
    );
  }
}
