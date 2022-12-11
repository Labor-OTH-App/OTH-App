import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DsgvoStatementScreen extends StatelessWidget {
  static const routeName = "/dsgvo-statement-screen";

  const DsgvoStatementScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.privacy_policy_title.toUpperCase()),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: const <Widget>[
              Text(
                "Datenschutzerklärung\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                  "Personenbezogene Daten (nachfolgend zumeist nur „Daten“ genannt) werden von uns nur im Rahmen der Erforderlichkeit sowie zum Zwecke der Bereitstellung einerfunktionsfähigen und nutzerfreundlichen Applikation für mobile Endgeräte, inklusive ihrerInhalte und der dort angebotenen Leistungen, verarbeitet.\n\n"
                  "Gemäß Art. 4 Ziffer 1. der Verordnung (EU) 2016/679, also der Datenschutz-Grundverordnung (nachfolgend nur „DSGVO“ genannt), gilt als „Verarbeitung“ jeder mit oder ohne Hilfe automatisierter Verfahren ausgeführter Vorgang oder jede solche Vorgangsreihe im Zusammenhang mit personenbezogenen Daten, wie das Erheben, das Erfassen, die Organisation, das Ordnen, die Speicherung, die Anpassung oder Veränderung, das Auslesen, das Abfragen, die Verwendung, die Offenlegung durch Übermittlung, Verbreitung oder eine andere Form der Bereitstellung, den Abgleich oder die Verknüpfung, die Einschränkung, das Löschen oder die Vernichtung.\n\n"
                  "Mit der nachfolgenden Datenschutzerklärung informieren wir Sie insbesondere über Art, Umfang, Zweck, Dauer und Rechtsgrundlage der Verarbeitung personenbezogener Daten, soweit wir entweder allein oder gemeinsam mit anderen über die Zwecke und Mittel der Verarbeitung entscheiden. Zudem informieren wir Sie nachfolgend über die von uns zu Optimierungszwecken sowie zur Steigerung der Nutzungsqualität eingesetzten Fremdkomponenten, soweit hierdurch Dritte Daten in wiederum eigener Verantwortung verarbeiten.\n\n"
                  "Unsere Datenschutzerklärung ist wie folgt gegliedert:\n\n"
                  "I. Informationen über uns als Verantwortliche\n"
                  "II. Rechte der Nutzer und Betroffenen\n"
                  "III. Informationen zur Datenverarbeitung\n\n"),
              Align(
                alignment: Alignment.topLeft,
                child: Text("I. Informationen über uns als Verantwortliche\n",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(
                  "Verantwortlicher Anbieter dieser Applikation im datenschutzrechtlichen Sinne ist:\n\n"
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
                  "Prüfeningerstr. 58\n"
                  "93049 Regensburg\n"
                  "Tel.: 0941 / 943-02\n"
                  "E-Mail: datenschutz@oth-regensburg.de\n\n"
                  "Jede betroffene Person kann sich jederzeit bei allen Fragen und Anregungen zum Datenschutz direkt an unseren Datenschutzbeauftragten wenden.\n\n"),
              Align(
                alignment: Alignment.topLeft,
                child: Text("II. Rechte der Nutzer und Betroffenen\n",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(
                  "Mit Blick auf die nachfolgend noch näher beschriebene Datenverarbeitung haben die Nutzer und Betroffenen das Recht\n\n"
                  "- auf Bestätigung, ob sie betreffende Daten verarbeitet werden, auf Auskunft über die verarbeiteten Daten, auf weitere Informationen über die Datenverarbeitung sowie auf Kopien der Daten (vgl. auch Art. 15 DSGVO);\n"
                  "- auf Berichtigung oder Vervollständigung unrichtiger bzw. unvollständiger Daten (vgl. auch Art. 16 DSGVO);\n"
                  "- auf unverzügliche Löschung der sie betreffenden Daten (vgl. auch Art. 17 DSGVO), oder, alternativ, soweit eine weitere Verarbeitung gemäß Art. 17 Abs. 3 DSGVO erforderlich ist, auf Einschränkung der Verarbeitung nach Maßgabe von Art. 18 DSGVO;\n"
                  "- auf Erhalt der sie betreffenden und von ihnen bereitgestellten Daten und auf Übermittlung dieser Daten an andere Anbieter/Verantwortliche (vgl. auch Art. 20 DSGVO);\n"
                  "- auf Beschwerde gegenüber der Aufsichtsbehörde, sofern sie der Ansicht sind, dass die sie betreffenden Daten durch den Anbieter unter Verstoß gegen datenschutzrechtliche Bestimmungen verarbeitet werden (vgl. auch Art. 77 DSGVO).\n\n"
                  "Darüber hinaus ist der Anbieter dazu verpflichtet, alle Empfänger, denen gegenüber Daten durch den Anbieter offengelegt worden sind, über jedwede Berichtigung oder Löschung von Daten oder die Einschränkung der Verarbeitung, die aufgrund der Artikel 16, 17 Abs. 1, 18 DSGVO erfolgt, zu unterrichten. Diese Verpflichtung besteht jedoch nicht, soweit diese Mitteilung unmöglich oder mit einem unverhältnismäßigen Aufwand verbunden ist. Unbeschadet dessen hat der Nutzer ein Recht auf Auskunft über diese Empfänger.\n"),
              Text(
                "Ebenfalls haben die Nutzer und Betroffenen nach Art. 21 DSGVO das Recht auf Widerspruch gegen die künftige Verarbeitung der sie betreffenden Daten, sofern die Daten durch den Anbieter nach Maßgabe von Art. 6 Abs. 1 lit. f) DSGVO verarbeitet werden. Insbesondere ist ein Widerspruch gegen die Datenverarbeitung zum Zwecke der Direktwerbung statthaft.\n\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text("III. Informationen zur Datenverarbeitung\n",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(
                  "Ihre bei Nutzung unserer Applikation verarbeiteten Daten werden gelöscht oder gesperrt, sobald der Zweck der Speicherung entfällt, der Löschung der Daten keine gesetzlichen Aufbewahrungspflichten entgegenstehen und nachfolgend keine anderslautenden Angaben zu einzelnen Verarbeitungsverfahren gemacht werden.\n\n"),
              // English version
              Text(
                "Privacy Policy\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                  "Personal data (usually referred to just as 'data' below) will only be processed by us to the extent necessary and for the purpose of providing a functional and user-friendly mobile application, including its contents, and the services offered there.\n\n"
                  "Per Art. 4 No. 1 of Regulation (EU) 2016/679, i.e. the General Data Protection Regulation (hereinafter referred to as the 'GDPR''), 'processing' refers to any operation or set of operations such as collection, recording, organization, structuring, storage, adaptation, alteration, retrieval, consultation, use, disclosure by transmission, dissemination, or otherwise making available, alignment, or combination, restriction, erasure, or destruction performed on personal data, whether by automated means or not.\n\n"
                  "The following privacy policy is intended to inform you in particular about the type, scope, purpose, duration, and legal basis for the processing of such data either under our own control or in conjunction with others. We also inform you below about the third-party components we use tooptimize our mobile application and improve the user experience which may result in said third parties also processing data they collect and control.\n\n"
                  "Our privacy policy is structured as follows:\n\n"
                  "I. Information about us as controllers of your data\n"
                  "II. The rights of users and data subjects\n"
                  "III. Information about the data processing\n\n"),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                    "I. Information about us as controllers of your data\n",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(
                  "The party responsible for this application (the 'controller') for purposes of data protection law is:\n\n"
                  "Ostbayerische Technische Hochschule Regensburg\n"
                  "Prüfeninger Str. 58\n"
                  "93049 Regensburg\n"
                  "Phone +49 (0) 941 943 02\n"
                  "Email: präsident@oth-regensburg.de\n\n"
                  "The Ostbayerische Technische Hochschule Regensburg is a public law body under Article 11(1) sentence 1 of the Bavarian Higher Education Act.\n"
                  "The Ostbayerische Technische Hochschule Regensburg is legally represented by the Chair of the University Board, Prof. Dr. Wolfgang Baier, President.\n"
                  "You will find further details/supervisory authority in the Legal Notice.\n\n"
                  "Contact information:\n\n"
                  "Ostbayerische Technische Hochschule Regensburg\n"
                  "Prüfeningerstr. 5893049 Regensburg\n"
                  "Phone 0941 / 943-02\n"
                  "Email: datenschutz@oth-regensburg.de\n\n"
                  "Any data subject can contact our data protection officer directly at any time with any questions and suggestions for data protection.\n\n"),
              Align(
                alignment: Alignment.topLeft,
                child: Text("II. The rights of users and data subjects\n",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(
                  "With regard to the data processing to be described in more detail below, users and data subjects have the right\n\n"
                  "- to confirmation of whether data concerning them is being processed, information about the data being processed, further information about the nature of the data processing, and copies of the data (cf. also Art. 15 GDPR);\n"
                  "- to correct or complete incorrect or incomplete data (cf. also Art. 16 GDPR);\n"
                  "- to the immediate deletion of data concerning them (cf. also Art. 17 DSGVO), or, alternatively, if further processing is necessary as stipulated in Art. 17 Para. 3 GDPR, to restrict said processing per Art. 18 GDPR;\n"
                  "- to receive copies of the data concerning them and/or provided by them and to have the same transmitted to other providers/controllers (cf. also Art. 20 GDPR);\n"
                  "- to file complaints with the supervisory authority if they believe that data concerning them is being processed by the controller in breach of data protection provisions (see also Art. 77 GDPR).\n\n"
                  "In addition, the controller is obliged to inform all recipients to whom it discloses data of any such corrections, deletions, or restrictions placed on processing the same per Art. 16, 17 Para. 1, 18 GDPR. However, this obligation does not apply if such notification is impossible or involves a disproportionate effort. Nevertheless, users have a right to information about these recipients.\n"),
              Text(
                "Likewise, under Art. 21 GDPR, users and data subjects have the right to object to the controller's future processing of their data pursuant to Art. 6 Para. 1 lit. f) GDPR. In particular, an objection to data processing for the purpose of direct advertising is permissible.\n\n",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text("III. Information about the data processing\n",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(
                  "Your data processed when using our applicationwill be deleted or blocked as soon as the purpose for its storage ceases to apply, provided the deletion of the same is not in breach of any statutory storage obligations or unless otherwise stipulated below.\n\n"),
            ],
          ),
        ),
      ),
    );
  }
}
