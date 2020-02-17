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
        child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                // Todo: Fix indent
                Text("Datenschutzerklärung\n", style: TextStyle(fontWeight: FontWeight.bold),),
                Text("Personenbezogene Daten (nachfolgend zumeist nur „Daten“ genannt) werden von uns nur im Rahmen der Erforderlichkeit sowie zum Zwecke der Bereitstellung einerfunktionsfähigen und nutzerfreundlichen Applikation für mobile Endgeräte, inklusive ihrerInhalte und der dort angebotenen Leistungen, verarbeitet.\n\n"
                     "Gemäß Art. 4 Ziffer 1. der Verordnung (EU) 2016/679, also der Datenschutz-Grundverordnung (nachfolgend nur „DSGVO“ genannt), gilt als „Verarbeitung“ jeder mit oder ohne Hilfe automatisierter Verfahren ausgeführter Vorgang oder jede solche Vorgangsreihe im Zusammenhang mit personenbezogenen Daten, wie das Erheben, das Erfassen, die Organisation, das Ordnen, die Speicherung, die Anpassung oder Veränderung, das Auslesen, das Abfragen, die Verwendung, die Offenlegung durch Übermittlung, Verbreitung oder eine andere Form der Bereitstellung, den Abgleich oder die Verknüpfung, die Einschränkung, das Löschen oder die Vernichtung.\n\n"
                     "Mit der nachfolgenden Datenschutzerklärung informieren wir Sie insbesondere über Art, Umfang, Zweck, Dauer und Rechtsgrundlage der Verarbeitung personenbezogener Daten, soweit wir entweder allein oder gemeinsam mit anderen über die Zwecke und Mittel der Verarbeitung entscheiden. Zudem informieren wir Sie nachfolgend über die von uns zu Optimierungszwecken sowie zur Steigerung der Nutzungsqualität eingesetzten Fremdkomponenten, soweit hierdurch Dritte Daten in wiederum eigener Verantwortung verarbeiten.\n\n"
                     "Unsere Datenschutzerklärung ist wie folgt gegliedert:\n\n"
                     "I. Informationen über uns als Verantwortliche\n"
                     "II. Rechte der Nutzer und Betroffenen\n"
                     "III. Informationen zur Datenverarbeitung\n\n"),
                Text("I. Informationen über uns als Verantwortliche\n", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("Verantwortlicher Anbieter dieser Applikationim datenschutzrechtlichen Sinne ist:\n\n"
                     "Ostbayerische Technische Hochschule Regensburg\n"
                     "Prüfeninger Str. 58\n"
                     "93049 Regensburg\n"
                     "Telefon +49 (0) 941 943 02\n"
                     "E-Mail: präsident@oth-regensburg.de\n\n"
                     "Die Ostbayerische Technische Hochschule Regensburg ist eine Körperschaft des öffentlichen Rechts gemäß Art. 11 Abs. 1 Satz 1 Bayerisches Hochschulgesetz.\n"
                     "Die Ostbayerische Technische Hochschule Regensburg wird vom Vorsitzenden der Hochschulleitung, Herrn Präsident Prof. Dr. Wolfgang Baier, gesetzlich vertreten.\n"
                     "Weitere Angaben/Aufsichtsbehörde finden Sie im Impressum.\n\n"
                     "Kontaktdaten:\n\n"
                     "Ostbayerische Technische Hochschule Regensburg\n"
                     "Prüfeningerstr. 5893049 Regensburg\n"
                     "Tel.: 0941 / 943-02\n"
                     "E-Mail: datenschutz@oth-regensburg.de\n\n"
                     "Jede betroffene Person kann sich jederzeit bei allen Fragen und Anregungen zum Datenschutz direkt an unseren Datenschutzbeauftragten wenden.\n\n"
                ),
                Text("II. Rechte der Nutzer und Betroffenen\n", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("Mit Blick auf die nachfolgend noch näher beschriebene Datenverarbeitung haben die Nutzer und Betroffenen das Recht\n\n"
                    "-  auf Bestätigung, ob sie betreffende Daten verarbeitet werden, auf Auskunft über die verarbeiteten Daten, auf weitere Informationen über die Datenverarbeitung sowie auf Kopien der Daten (vgl. auch Art. 15 DSGVO);\n"
                    "- auf Berichtigung oder Vervollständigung unrichtiger bzw. unvollständiger Daten (vgl. auch Art. 16 DSGVO);\n"
                    "- auf unverzügliche Löschung der sie betreffenden Daten (vgl. auch Art. 17 DSGVO), oder, alternativ, soweit eine weitere Verarbeitung gemäß Art. 17 Abs. 3 DSGVO erforderlich ist, auf Einschränkung der Verarbeitung nach Maßgabe von Art. 18 DSGVO;\n"
                    "- auf Erhalt der sie betreffenden und von ihnen bereitgestellten Daten und auf Übermittlung dieser Daten an andere Anbieter/Verantwortliche (vgl. auch Art. 20 DSGVO);\n"
                    "- auf Beschwerde gegenüber der Aufsichtsbehörde, sofern sie der Ansicht sind, dass die sie betreffenden Daten durch den Anbieter unter Verstoß gegen datenschutzrechtliche Bestimmungen verarbeitet werden (vgl. auch Art. 77 DSGVO).\n\n"
                    "Darüber hinaus ist der Anbieter dazu verpflichtet, alle Empfänger, denen gegenüber Daten durch den Anbieter offengelegt worden sind, über jedwede Berichtigung oder Löschung von Daten oder die Einschränkung der Verarbeitung, die aufgrund der Artikel 16, 17 Abs. 1, 18 DSGVO erfolgt, zu unterrichten. Diese Verpflichtung besteht jedoch nicht, soweit diese Mitteilung unmöglich oder mit einem unverhältnismäßigen Aufwand verbunden ist. Unbeschadet dessen hat der Nutzer ein Recht auf Auskunft über diese Empfänger.\n"
                ),
                Text("Ebenfalls haben die Nutzer und Betroffenen nach Art. 21 DSGVO das Recht auf Widerspruch gegen die künftige Verarbeitung der sie betreffenden Daten, sofern die Daten durch den Anbieter nach Maßgabe von Art. 6 Abs. 1 lit. f) DSGVO verarbeitet werden. Insbesondere ist ein Widerspruch gegen die Datenverarbeitung zum Zwecke der Direktwerbung statthaft\n\n", style: TextStyle(fontWeight: FontWeight.bold),),
                Text("III. Informationen zur Datenverarbeitung\n", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("hre bei Nutzung unsererApplikationverarbeiteten Daten werden gelöscht oder gesperrt, sobald der Zweck der Speicherung entfällt, der Löschung der Daten keine gesetzlichen Aufbewahrungspflichten entgegenstehen und nachfolgend keine anderslautenden Angaben zu einzelnen Verarbeitungsverfahren gemacht werden.\n\n"),
                // Todo: English version
              ],
            ),
          ),
      ),
    );
  }
}
