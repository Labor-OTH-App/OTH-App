import 'package:flutter/material.dart';


class DsgvoStatementScreen extends StatelessWidget {
  static const routeName = "/dsgvo-statement-screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Datenschutzerklärung"),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              //mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text("Datenschutzerklärung\n", style: TextStyle(fontWeight: FontWeight.bold),),
                Text("Personenbezogene Daten (nachfolgend zumeist nur „Daten“ genannt) werden von uns nur im Rahmen der Erforderlichkeit sowie zum Zwecke der Bereitstellung einerfunktionsfähigen und nutzerfreundlichen Applikation für mobile Endgeräte, inklusive ihrerInhalte und der dort angebotenen Leistungen, verarbeitet.\n\n"
                     "Gemäß Art. 4 Ziffer 1. der Verordnung (EU) 2016/679, also der Datenschutz-Grundverordnung (nachfolgend nur „DSGVO“ genannt), gilt als „Verarbeitung“ jeder mit oder ohne Hilfe automatisierter Verfahren ausgeführter Vorgang oder jede solche Vorgangsreihe im Zusammenhang mit personenbezogenen Daten, wie das Erheben, das Erfassen, die Organisation, das Ordnen, die Speicherung, die Anpassung oder Veränderung, das Auslesen, das Abfragen, die Verwendung, die Offenlegung durch Übermittlung, Verbreitung oder eine andere Form der Bereitstellung, den Abgleich oder die Verknüpfung, die Einschränkung, das Löschen oder die Vernichtung.\n\n"
                     "Mit der nachfolgenden Datenschutzerklärung informieren wir Sie insbesondere über Art, Umfang, Zweck, Dauer und Rechtsgrundlage der Verarbeitung personenbezogener Daten, soweit wir entweder allein oder gemeinsam mit anderen über die Zwecke und Mittel der Verarbeitung entscheiden. Zudem informieren wir Sie nachfolgend über die von uns zu Optimierungszwecken sowie zur Steigerung der Nutzungsqualität eingesetzten Fremdkomponenten, soweit hierdurch Dritte Daten in wiederum eigener Verantwortung verarbeiten.\n\n"
                     "Unsere Datenschutzerklärung ist wie folgt gegliedert:\n\n"
                     "I. Informationen über uns als Verantwortliche\n"
                     "II. Rechte der Nutzer und Betroffenen\n"
                     "III. Informationen zur Datenverarbeitung\n\n"),
                Text("I. Informationen über uns als Verantwortliche\n\n", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("Verantwortlicher Anbieter dieser Applikationim datenschutzrechtlichen Sinne ist:\n\n"
                     "Ostbayerische Technische Hochschule Regensburg\n"
                     "Prüfeninger Str. 58"),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
