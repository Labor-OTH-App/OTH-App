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
<<<<<<< HEAD
            children: const <Widget>[
              Text("Hilfe \n",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(
                  "Hier erfährst du wie du die App optimal benutzen kannst und es werden häufig gestellte Fragen beantwortet. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Fahrpläne \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                  "Sobald du deinen Standort ausgewählt hast werden dir die nächsten abgehenden Busse angezeigt. Dabei ist 'OTH-Regensburg' die Haltestelle an der Universitätsstraße und 'Techcampus / OTH' ist an der Galgenbergstraße. 'Prüfening' ist im Westen von Regensburg und 'Universität Regensburg' ist nördlich der OTH an der Universitätsstraße. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Kalender \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                  "Alle öffentlichen Termine. Dieses Widget ist nicht für für deinen eigenen Termine etc. gedacht. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Mensaplan \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                  "Hier kannst du deinen Stadtort auswählen und den Tag bestimmen. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Jobbörse \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text("Offene Stellen in und außerhalb Regensburgs. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Neuigkeiten \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text("  \n", style: TextStyle(fontSize: 16)),
              Text("Lernraumsuche \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                  "Du bist spät dran? Hier wird dir der schnellste Weg zu deinem Hörsaal gezeigt. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Stundenplan \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                  "Hier kannst du einen eigenen Stundenplan erstellen. Aber die Daten sind nur lokal in der App gespeichert. Wenn du die OTH-App deinstalliert sind auch die Daten verloren.  \n",
                  style: TextStyle(fontSize: 16)),
              Text("Nützliche Links \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                  "Empfehlungen von anderen Studierenden, die sich empfehlt haben! \n",
                  style: TextStyle(fontSize: 16)),
              Text("Campus Navigation \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text("Übersicht über den Campus \n",
                  style: TextStyle(fontSize: 16)),
              SizedBox(
                height: 40,
              ),
              Text("FAQs \n",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
=======
            children: const <Widget> [
              const Text(
                  "Hilfe\n",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Text(
                  "Hier erfährst du wie du die App optimal benutzen kannst und es werden häufig gestellte Fragen beantwortet. \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Zu guter Letzt möchten wir uns noch bei Jule Brischar für die Ausarbeitung der Product Pages und für die Gestaltung der Plakate bedanken, sowie bei Liam McNeilly, Anna Ströb, Paul Koperski und Regina Griesbeck für ihr Engagement und die Richtungsvorgabe des gesamten Projekts.\n",
                  style: TextStyle(fontSize: 16)),

>>>>>>> efed40c (Structure for the help page added)
            ],
          ),
        ),
      ),
    );
  }
}
