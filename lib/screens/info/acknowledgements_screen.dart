import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../services/languages_service.dart';

class AcknowledgementsScreen extends StatelessWidget {
  static const routeName = "/acknowledgement-screen";

  const AcknowledgementsScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.acknowledgements_title),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Image.asset('assets/images/studv_logo.png'),
              const SizedBox(
                height: 20,
              ),
              Provider.of<LanguagesService>(context).isGermanOn
                  ? const Text(
                      "Im Namen aller Studierenden der OTH-Regensburg dankt die Studierendenvertretung allen Helfer:innen, der Hochschulleitung und vor allem den Entwickler:innen selbst für Ihre tatkräftige Unterstützung bei der Realisierung der OTH-App.\n",
                      style: TextStyle(fontSize: 16))
                  : const Text(
                      "In the name of all students of the OTH Regensburg, the student council would like to thank all helpers, the university management and especially the developers themselves for their active support in the realization of the OTH app.\n",
                      style: TextStyle(fontSize: 16)),
              Provider.of<LanguagesService>(context).isGermanOn
                  ? const Text(
                      "Die ursprüngliche, lang überfällige, Idee einer Campus App entstammte der Studierendenvertretung bereits vor längerer Zeit. Im Wintersemester 18/19 nahm dies erste konkretere Züge an, als im Rahmen eines Studienmoduls in der Fakultät IM Studierende erste Klickdummies erstellten. Adrian Hammes und Simon Schwarzmann ebneten somit den Weg, dass im Wintersemester 19/20 endlich mit der konkreten Programmierung einer App gestartet werden konnte.\n",
                      style: TextStyle(fontSize: 16))
                  : const Text(
                      "The original, long overdue, idea of a campus app came from the student council a long time ago. In the winter semester of 18/19, this took its first concrete shape when students created the first click dummies as part of a study module in the IM faculty. Adrian Hammes and Simon Schwarzmann thus paved the way for the actual programming of an app to finally begin in the winter semester 19/20.\n",
                      style: TextStyle(fontSize: 16)),
              Provider.of<LanguagesService>(context).isGermanOn
                  ? const Text(
                      "Wir bedanken uns bei den Professoren Dr. Markus Heckner, Dr. Daniel Jobst und Dr. Jan Dünnweber, welche mit dem Projekt OTH-App einen wichtigen Grundstein legten. Im weiteren Verlauf sorgten sie zusammen mit den Professoren Dr. Michael Bulenda und Dr. Carsten Kern außerdem für die organisatorischen und rechtlichen Rahmenbedingungen für eine erfolgreiche Entwicklung an der Fakultät Informatik und Mathematik.\n",
                      style: TextStyle(fontSize: 16))
                  : const Text(
                      "We would like to thank Professors Dr. Markus Heckner, Dr. Daniel Jobst and Dr. Jan Dünnweber, who laid an important foundation stone with the OTH app project. In the further course, together with Professors Dr. Michael Bulenda and Dr. Carsten Kern, they also provided the organizational and legal framework for a successful development at the Faculty of Computer Science and Mathematics.\n",
                      style: TextStyle(fontSize: 16)),
              Provider.of<LanguagesService>(context).isGermanOn
                  ? const Text(
                      "Des Weiteren gilt unser Dank dem Verein der Freunde der OTH Regensburg e.V., insbesondere dem Vorstandsvorsitzenden Eduard Wagner. Er trug durch sein beständiges Engagement und vor allem durch ein hohes Maß an Lösungsorientierung und Innovation maßgeblich zu einem reibungslosen Ablauf des Entwicklungsprozesses bei.\n",
                      style: TextStyle(fontSize: 16))
                  : const Text(
                      "Furthermore, we would like to thank the Association of Friends of the OTH Regensburg e.V., especially its chairman Eduard Wagner. He contributed significantly to the smooth running of the development process through his constant commitment and, above all, through a high degree of solution orientation and innovation.\n",
                      style: TextStyle(fontSize: 16)),
              Provider.of<LanguagesService>(context).isGermanOn
                  ? const Text(
                      "Unser größter Dank gilt unseren Studierenden, welche fakultätsübergreifend ein Team aus Entwickler:innen und Designer:innen gebildet haben und seit dem Wintersemester 19/20 an der OTH App arbeiten. Ihre hervorragende Zusammenarbeit untereinander, sowie mit allen beteiligten Helfer:innen, führte zu dem Erfolg der OTH App. Die folgenden Studierenden haben an der organisatorischen und technischen Umsetzung der App gearbeitet:\n",
                      style: TextStyle(fontSize: 16))
                  : const Text(
                      "Our greatest thanks go to our students, who formed a team of developers and designers across all faculties and have been working on the OTH app since the winter semester 19/20. Their excellent collaboration with each other, as well as with all the helpers involved, led to the success of the OTH App. The following students worked on the organizational and technical implementation of the app:\n",
                      style: TextStyle(fontSize: 16)),
              const Text(
                  // NAMES SORTED ALPHABETICALLY
                  "Johanna Bartko, Philipp Beck, Bastian Beier, Giulia von Canal, Constantin Engl, Jonathan Evenari, Robert Fent, Tim Fischer, Dennis Fitzek, Anna Graml, Regina Griesbeck, Johannes Haindl, Julia Hamburg, Haydar Hamed-Jaber, Lisa Hofmann, Song-Hao Huang, Katharina Huber, Max Kandzia, Dominik Kienlein, Jonas Lehner, Adrian Leik, Christoph Loy, Liam McNeilly, Markus Moser, Simon Oppowa, Noah Petermann, Nicolas Rohrmaier, Andreas Rustler, Marc Schaeuffele, Jonas Schimmer, Manuel Schoenberger, Jonas Schroll, Christian Schütz, Balin Shakur, Fabian Vilsmeier, Michael Wagner, Sandra Weikl, Zihan Zhu\n",
                  textAlign: TextAlign.justify,
                  style: TextStyle(fontSize: 14)),
              Provider.of<LanguagesService>(context).isGermanOn
                  ? const Text(
                      "Für die visuelle Umsetzung bedanken wir uns bei Orhan Akbulut, welcher mit großer Fachkompetenz im Bereich Industrie Design maßgeblich die Gestaltung der App beeinflusste.\n",
                      style: TextStyle(fontSize: 16))
                  : const Text(
                      "For the visual realization we would like to thank Orhan Akbulut, who significantly influenced the design of the app with his great expertise in the field of industrial design.\n",
                      style: TextStyle(fontSize: 16)),
              Provider.of<LanguagesService>(context).isGermanOn
                  ? const Text(
                      "Besonderer Dank gilt auch dem Teil der Studierendenvertretung, welcher sich seit Beginn des Projekts an der Richtungsvorgabe und dem Erfolg des Projekts beteiligt haben.\n",
                      style: TextStyle(fontSize: 16))
                  : const Text(
                      "Special thanks also go to the part of the student council that has been involved in the direction and success of the project since its inception.",
                      style: TextStyle(fontSize: 16)),
              Provider.of<LanguagesService>(context).isGermanOn
                  ? const Text(
                      "Außerdem danken wir den Angehörigen der Hochschulleitung, welche die Rahmenbedingungen für die Umsetzung der App schufen. Hier gilt unser Dank besonders unserem Vizekanzler, Herrn Utto Spielbauer, welcher uns bei juristischen Fragen stets zur Seite stand.\n",
                      style: TextStyle(fontSize: 16))
                  : const Text(
                      "We would also like to thank the members of the university management who created the framework conditions for the implementation of the app. We would especially like to thank our Vice Chancellor, Mr. Utto Spielbauer, who always supported us with legal questions.",
                      style: TextStyle(fontSize: 16)),
              Provider.of<LanguagesService>(context).isGermanOn
                  ? const Text(
                      "Zu guter Letzt möchten wir uns noch bei Jule Brischar für die Ausarbeitung der Product Pages und für die Gestaltung der Plakate bedanken, sowie bei Liam McNeilly, Anna Ströb, Paul Koperski und Regina Griesbeck für ihr Engagement und die Richtungsvorgabe des gesamten Projekts.\n",
                      style: TextStyle(fontSize: 16))
                  : const Text(
                      "Last but not least, we would like to thank Jule Brischar for creating the product pages and designing the posters, as well as Liam McNeilly, Anna Ströb, Paul Koperski and Regina Griesbeck for their dedication and directional guidance throughout the project.",
                      style: TextStyle(fontSize: 16)),
              Align(
                  alignment: Alignment.topLeft,
                  child: Provider.of<LanguagesService>(context).isGermanOn
                      ? const Text("Im Namen der Studierendenvertretung",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16))
                      : const Text("In the Name of the Student Council",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16))),
            ],
          ),
        ),
      ),
    );
  }
}
