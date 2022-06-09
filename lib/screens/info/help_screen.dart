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
                  "Hier findest du alle öffentlichen Termine der OTH Regensburg. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Mensaplan \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                  "Hier findest du die aktuellen Gerichte in der Mensa/ Cafeteria der OTH Regensburg und der Universität Regensburg. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Jobbörse \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text("Offene Stellen in und außerhalb Regensburgs. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Neuigkeiten \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text("Hier siehst du Neuigkeiten von deiner Fakultät. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Lernraumsuche \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                  "Hier findest du eine Übersicht über aktuell (freie) Räume der OTH Regensburg \n",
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
                  "Hier findest du nützliche Links rund um die Organisation deines Studiums. \n",
                  style: TextStyle(fontSize: 16)),
              Text("Campus Navigation \n",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                  "Hier kannst du zwischen den Räumen der Universität Regensburg oder OTH Regensburg navigieren \n",
                  style: TextStyle(fontSize: 16)),
              SizedBox(
                height: 40,
              ),
              Text("FAQs \n",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
