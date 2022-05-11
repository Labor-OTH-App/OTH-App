import 'package:flutter/material.dart';

class AcknowledgementsScreen extends StatelessWidget {
  static const routeName = "/acknowledgement-screen";

  const AcknowledgementsScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Danksagung"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Image.asset(
                "assets/images/studv_logo.png",
              ),
              const SizedBox(
                height: 20,
              ),
              const Text(
                  "Im Namen aller Studierenden der OTH-Regensburg dankt die Studierendenvertretung allen Helfer:innen, der Hochschulleitung und vor allem den Entwickler:innen selbst für Ihre tatkräftige Unterstützung bei der Realisierung der OTH-App.\n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Die ursprüngliche, lang überfällige, Idee einer Campus App entstammte der Studierendenvertretung bereits vor längerer Zeit. Im Wintersemester 18/19 nahm dies erste konkretere Züge an, als im Rahmen eines Studienmoduls in der Fakultät IM Studierende erste Klickdummies erstellten. Adrian Hammes und Simon Schwarzmann ebneten somit den Weg, dass im Wintersemester 19/20 endlich mit der konkreten Programmierung einer App gestartet werden konnte.\n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Wir bedanken uns bei den Professoren Dr. Markus Heckner, Dr. Daniel Jobst und Dr. Jan Dünnweber, welche mit dem Projekt OTH-App einen wichtigen Grundstein legten. Im weiteren Verlauf sorgten sie zusammen mit den Professoren Dr. Michael Bulenda und Dr. Carsten Kern außerdem für die organisatorischen und rechtlichen Rahmenbedingungen für eine erfolgreiche Entwicklung an der Fakultät Informatik und Mathematik.\n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Des Weiteren gilt unser Dank dem Verein der Freunde der OTH Regensburg e.V., insbesondere dem Vorstandsvorsitzenden Eduard Wagner. Er trug durch sein beständiges Engagement und vor allem durch ein hohes Maß an Lösungsorientierung und Innovation maßgeblich zu einem reibungslosen Ablauf des Entwicklungsprozesses bei.\n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Unser größter Dank gilt unseren Studierenden, welche fakultätsübergreifend ein Team aus Entwickler:innen und Designer:innen gebildet haben und seit dem Wintersemester 19/20 an der OTH App arbeiten. Ihre hervorragende Zusammenarbeit untereinander, sowie mit allen beteiligten Helfer:innen, führte zu dem Erfolg der OTH App. Die folgenden Studierenden haben an der organisatorischen und technischen Umsetzung der App gearbeitet:\n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  // NAMES SORTED ALPHABETICALLY
                  "Johanna Bartko, Philipp Beck, Bastian Beier, Giulia von Canal, Constantin Engl, Jonathan Evenari, Robert Fent, Tim Fischer, Dennis Fitzek, Anna Graml, Regina Griesbeck, Johannes Haindl, Julia Hamburg, Haydar Hamed-Jaber, Lisa Hofmann, Song-Hao Huang, Katharina Huber, Max Kandzia, Dominik Kienlein, Jonas Lehner, Adrian Leik, Christoph Loy, Liam McNeilly, Markus Moser, Simon Oppowa, Noah Petermann, Nicolas Rohrmaier, Andreas Rustler, Marc Schaeuffele, Jonas Schimmer, Manuel Schoenberger, Jonas Schroll, Christian Schütz, Balin Shakur, Fabian Vilsmeier, Michael Wagner, Sandra Weikl, Zihan Zhu\n",
                  textAlign: TextAlign.justify,
                  style: TextStyle(fontSize: 14)),
              const Text(
                  "Für die visuelle Umsetzung bedanken wir uns bei Orhan Akbulut, welcher mit großer Fachkompetenz im Bereich Industrie Design maßgeblich die Gestaltung der App beeinflusste.\n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Besonderer Dank gilt auch dem Teil der Studierendenvertretung, welcher sich seit Beginn des Projekts an der Richtungsvorgabe und dem Erfolg des Projekts beteiligt haben.\n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Außerdem danken wir den Angehörigen der Hochschulleitung, welche die Rahmenbedingungen für die Umsetzung der App schufen. Hier gilt unser Dank besonders unserem Vizekanzler, Herrn Utto Spielbauer, welcher uns bei juristischen Fragen stets zur Seite stand.\n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Zu guter Letzt möchten wir uns noch bei Jule Brischar für die Ausarbeitung der Product Pages und für die Gestaltung der Plakate bedanken, sowie bei Liam McNeilly, Anna Ströb, Paul Koperski und Regina Griesbeck für ihr Engagement und die Richtungsvorgabe des gesamten Projekts.\n",
                  style: TextStyle(fontSize: 16)),
              const Align(
                  alignment: Alignment.topLeft,
                  child: Text("Im Namen der Studierendenvertretung",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16))),
            ],
          ),
        ),
      ),
    );
  }
}
