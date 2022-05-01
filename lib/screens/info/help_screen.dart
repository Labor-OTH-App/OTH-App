import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  static const routeName = "/help-screen";

  const HelpScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hilfe"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: const <Widget> [
              const Text(
                  "Hilfe \n",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const Text(
                  "Hier erfährst du wie du die App optimal benutzen kannst und es werden häufig gestellte Fragen beantwortet. \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Fahrpläne \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text(
                  "Sobald du deinen Standort ausgewählt hast werden dir die nächsten abgehenden Busse angezeigt. Dabei ist 'OTH-Regensburg' die Haltestelle an der Universitätsstraße und 'Techcampus / OTH' ist an der Galgenbergstraße. 'Prüfening' ist im Westen von Regensburg und 'Universität Regensburg' ist nördlich der OTH an der Universitätsstraße. \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Kalender \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text(
                  "Alle öffentlichen Termine. Dieses Widget ist nicht für für deinen eigenen Termine etc. gedacht. \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Mensaplan \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text(
                  "Hier kannst du deinen Stadtort auswählen und den Tag bestimmen. \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Jobbörse \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text(
                  "Offene Stellen in und außerhalb Regensburgs. \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Neuigkeiten \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text(
                  "ff \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Lernraumsuche \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text(
                  "Du bist spät dran? Hier wird dir der schnellste Weg zu deinem Hörsaal gezeigt. \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Stundenplan \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text(
                  "Hier kannst du einen eigenen Stundenplan erstellen. Aber die Daten sind nur lokal in der App gespeichert. Wenn du die OTH-App deinstalliert sind auch die Daten verloren.  \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Nützliche Links \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text(
                  "Empfehlungen von anderen Studierenden, die sich empfehlt haben! \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Campus Navigation \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text(
                  "Übersicht über den Campus \n",
                  style: TextStyle(fontSize: 16)),
              const SizedBox(
                height: 40,
              ),
              const Text(
                  "FAQs \n",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
