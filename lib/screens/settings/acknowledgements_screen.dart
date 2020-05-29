import 'package:flutter/material.dart';


class AcknowledgementsScreen extends StatelessWidget {
  static const routeName = "/acknowledgement-screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Danksagung"),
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
              SizedBox(height: 20,),
              Text("Im Namen aller Studierenden der OTH-Regensburg dankt die Studierendenvertretung allen Helfern und Helferinnen, der Hochschulleitung und vor allem den Entwicklerinnen und Entwicklern selbst für Ihre tatkräftige Unterstützung bei der Realisierung der OTH-App.\n"),
              Text("Die ursprüngliche, lang überfällige, Idee einer Campus App entstammte der Studierendenvertretung bereits vor längerer Zeit. Im Wintersemester 18/19 nahm dies erste konkretere Züge an, als im Rahmen eines Studienmoduls in der Fakultät IM Studierende erste Klickdummies erstellten. Adrian Hammes und Simon Schwarzmann ebneten somit den Weg, dass im Wintersemester 19/20 endlich mit der konkreten Programmierung einer App gestartet werden konnte.\n"),
              Text("Wir bedanken uns bei den Professoren Dr. Markus Heckner und Dr. Daniel Jobst, welche mit dem Projekt OTH-App einen wichtigen Grundstein legten. Im weiteren Verlauf sorgten sie außerdem für die organisatorischen und rechtlichen Rahmenbedingungen für eine erfolgreiche Fertigstellung.\n"),
              Text("Des Weiteren gilt unser Dank dem Verein der Freunde der OTH e.V., insbesondere dem Vorstandsvorsitzenden Eduard Wagner. Er trug durch sein beständiges Engagement und vor allem durch ein hohes Maß an Lösungsorientierung und Innovation maßgeblich zu einem reibungslosen Ablauf des Entwicklungsprozesses bei.\n"),
              Text("Der größte Dank geht an unser Entwicklerteam, ohne die das ganze Projekt nicht möglich gewesen wäre. Ihre hervorragende Zusammenarbeit untereinander, sowie mit allen beteiligten Helfer*innen, führte zu dem Erfolg der OTH-APP. Die folgenden Studierenden haben an der organisatorischen und technischen Umsetzung der App gearbeitet:\n\nJonas Schroll, Jonas Lehner, Balin Shakur, Christoph Loy, Jonathan Evenari, Lisa Hofmann, Max Kandzia, Michael Wagner und Philipp Beck.\n"),
              Text("Für die visuelle Umsetzung bedanken wir uns bei Orhan Akbulut, welcher mit großer Fachkompetenz im Bereich Industrie Design maßgeblich die Gestaltung der App beeinflusste.\n"),
              Text("Außerdem danken wir den Angehörigen der Hochschulleitung, welche die Rahmenbedingungen für die Umsetzung der App schufen. Hier gilt unser Dank besonders unserem Vizekanzler, Herrn Utto Spielbauer, welcher uns bei juristische Fragen stets zur Seite stand.\n"),
              Text("Zu guter Letzt möchten wir uns noch bei Jule Brischar für die Ausarbeitung der Product Pages und für die Gestaltung der Plakate bedanken, sowie bei Liam McNeilly, Anna Ströb und Paul Koperski für ihr Engagement und die Richtungsvorgabe des gesamten Projekts.\n"),
              Align(alignment: Alignment.topLeft, child: Text("Im Namen der Studierendenvertretung", style: TextStyle(fontWeight: FontWeight.bold)),)
            ],
          ),
        ),
      ),
    );
  }
}