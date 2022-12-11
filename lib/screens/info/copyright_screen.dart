import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CopyrightScreen extends StatelessWidget {
  static const routeName = "/copyright-screen";

  const CopyrightScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.imprint_title.toUpperCase()),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: const <Widget>[
              Text(
                  "Informationen gemäß § 5 Telemediengesetz und § 55 Rundfunkstaatsvertrag\n\n"),
              Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    "Herausgeber\n",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  )),
              Align(
                alignment: Alignment.topLeft,
                child: Text("Ostbayerische Technische Hochschule Regensburg\n"
                    "Prüfeninger Str. 58\n"
                    "93049 Regensburg\n"
                    "Telefon +49 (0) 941 943 02\n"
                    "Telefax +49 (0) 941 943 – 1422\n"
                    "E-Mail: praesident@oth-regensburg.de\n"
                    "Internet: www.oth-regensburg.de\n"
                    "USt-ID-Nr.: DE 250211285\n\n"),
              ),
              Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    "Design und Programmierung\n",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  )),
              Text("Fakultät Informatik und Mathematik\n"
                  "Ostbayerische Technische Hochschule Regensburg                  \n\n"),
              Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    "Rechtsform\n",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  )),
              Text(
                  "Die Ostbayerische Technische Hochschule Regensburg ist eine Körperschaft des öffentlichen Rechts gemäß Art. 11 Abs. 1 Satz 1 Bayerisches Hochschulgesetz.\n"
                  "Sie nimmt eigene Angelegenheiten als Körperschaft (Körperschaftsangelegenheiten), staatliche Angelegenheitenals staatliche Einrichtung wahr – Art. 12 Abs. 1 Bayerisches Hochschulgesetz.\n\n"),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  "Vertretungsberechtigte Person\n",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                  "Die Ostbayerische Technische Hochschule Regensburg wird vom Vorsitzenden der Hochschulleitung, Herrn Präsident Prof. Dr. Wolfgang Baier, gesetzlich vertreten.\n\n"),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  "Aufsichtsbehörde\n",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text("Bayerisches Staatsministerium für Wissenschaft und Kunst\n"
                  "Salvatorstraße 2\n"
                  "80333 München\n"
                  "Internet: https://www.stmwk.bayern.de/\n"
                  "Die Aufsichtsbefugnisse des Staatsministeriums ergeben sich aus den Einzelbestimmungen des BayHSchG.\n\n"),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  "Verantwortlicher im Sinne des § 55 Abs. 2 Rundfunkstaatsvertrag\n",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                  "Verantwortlicher im Sinne des § 55 Abs. 2 Rundfunkstaatsvertrag ist der Präsident, Herr Prof. Dr. Wolfgang Baier. Für namentliche oder mit einem gesonderten Impressum gekennzeichnete Beiträge/Seiten liegt die Verantwortung gem. § 55 Abs.2 Rundfunkstaatsvertrag bei den jeweiligen Autorinnen und Autoren. In jedem Fall lautet die Anschrift Ostbayerische Technische Hochschule Regensburg, Prüfeninger Str. 58, 93049 Regensburg\n\n"),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  "Haftungsausschluss\n",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                  "Die Ostbayerische Technische Hochschule hat alle in ihrem Bereich bereitgestellten Informationen nach bestem Wissen und Gewissen erarbeitet und geprüft. Es wird jedoch keine Gewähr für die Aktualität, Richtigkeit, Vollständigkeit oder Qualität und jederzeitige Verfügbarkeit der bereit gestellten Informationen übernommen. Unbeschadet der Regelungen des § 675 Absatz 2 BGB gilt für das bereitgestellte Informationsangebot Folgendes:\n"),
              Text(
                  "Es wird nicht gehaftet für Schäden, die durch die Nutzung oder Nichtnutzung der in der App angebotenen Informationen der Ostbayerischen Technischen Hochschule Regensburg entstehen. Der Haftungsausschluss gilt nicht, soweit die Vorschriften des § 839 BGB (Haftung bei Amtspflichtverletzung) einschlägig sind. Für etwaige Schäden, die beim Aufrufen oder Herunterladen von Daten durch Computerviren oder der Installation oder Nutzung von Software verursacht werden, wird nicht gehaftet. Namentlich gekennzeichnete Internetseiten geben die Auffassungen und Erkenntnisse der abfassenden Personen wieder. Die Ostbayerische Technische Hochschule behält es sich ausdrücklich vor, einzelne Webseiten oder das gesamte Angebot ohne gesonderte Ankündigung zu verändern, zu ergänzen, zu löschen oder die Veröffentlichung zeitweise oder endgültig einzustellen.\n\n"),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  "Urheberrecht\n",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                  "Die durch die Seitenbetreiber erstellten Inhalte und Werke auf diesen Seiten unterliegen dem deutschen Urheberrecht. Die Vervielfältigung, Bearbeitung, Verbreitung und jede Art der Verwertung außerhalb der Grenzen des Urheberrechtes bedürfen der schriftlichen Zustimmung des jeweiligen Autors bzw. Erstellers. Downloads und Kopien dieser Seite sind nur für den privaten, nicht kommerziellen Gebrauch gestattet.\n"),
              Text(
                  "Soweit die Inhalte auf dieser Seite nicht vom Betreiber erstellt wurden, werden die Urheberrechte Dritter beachtet. Insbesondere werden Inhalte Dritter als solche gekennzeichnet. Sollten Sie trotzdem auf eine Urheberrechtsverletzung aufmerksam werden, bitten wir um einen entsprechenden Hinweis. BeiBekanntwerden von Rechtsverletzungen werden wir derartige Inhalte umgehend entfernen."),
            ],
          ),
        ),
      ),
    );
  }
}
