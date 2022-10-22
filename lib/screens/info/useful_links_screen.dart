import 'package:flutter/material.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../services/languages_service.dart';

class UsefulLinksScreen extends StatelessWidget {
  static const routeName = "/useful-links-screen";
  static const Map<String, String> linksToModuleHandBooks = {
    'ANK':
        'https://www.oth-regensburg.de/fakultaeten/angewandte-natur-und-kulturwissenschaften/studierende.html#panel-3042-2',
    'ARC':
        'https://www.oth-regensburg.de/fakultaeten/architektur/studiengaenge/katalog-der-modulhandbuecher.html',
    'BAU':
        'https://www.oth-regensburg.de/fakultaeten/bauingenieurwesen/studierende.html#panel-302-3',
    'BW':
        'https://www.oth-regensburg.de/fakultaeten/betriebswirtschaft/studierende.html#panel-55581-2',
    'EI':
        'https://www.oth-regensburg.de/fakultaeten/elektro-und-informationstechnik/studierende.html#panel-393-6',
    'MB':
        'https://www.oth-regensburg.de/de/fakultaeten/maschinenbau/studiengaenge/katalog-der-modulhandbuecher.html',
    'ASG':
        'https://www.oth-regensburg.de/fakultaeten/angewandte-sozial-und-gesundheitswissenschaften/studierende.html#panel-1691-2',
    'IM':
        'https://www.oth-regensburg.de/de/fakultaeten/informatik-und-mathematik/studierende.html#panel-505-2',
    'AL': '',
    'EXT': ''
  };

  const UsefulLinksScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Provider.of<LanguagesService>(context).isGermanOn
            ? const Text("Nützliche Links")
            : const Text("Useful links"),
      ),
      body: ListView(
        children: [
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Akademisches Auslandsamt'
                  : 'International Office',
              'https://www.oth-regensburg.de/international.html',
              Icons.local_airport_sharp),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Allgemeine Studienberatung'
                  : 'General study counseling',
              'https://www.oth-regensburg.de/studium/service-und-beratung/allgemeine-studienberatung.html',
              Icons.question_answer_outlined),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Allgemeine Umfragen an Studierende'
                  : 'General surveys to students',
              'https://elearning.uni-regensburg.de/enrol/index.php?id=32438',
              Icons.poll_outlined),
          buildListTile(
              'Alumni',
              'https://his.othr.de/qisserver/pages/cs/sys/portal/hisinoneStartPage.faces?chco=y',
              Icons.school),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Beratung bei sexueller Belästigung und Diskriminierung'
                  : 'Sexual harassment and discrimination counseling',
              'https://www.oth-regensburg.de/studium/service-und-beratung/gender-und-diversity/sexuelle-belaestigung-und-diskriminierung.html#panel-19429-0',
              Icons.group_outlined),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Bibliothek'
                  : 'Library',
              'https://www.oth-regensburg.de/hochschule/einrichtungen/hochschulbibliothek.html',
              Icons.library_books),
          buildListTile(
              'Connecta Regensburg',
              'https://connecta-regensburg.de/downloads/',
              Icons.calendar_month),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Bibliothek Katalog'
                  : 'Library catalog',
              'https://www.regensburger-katalog.de/TouchPoint/start.do?Language=de&View=ubr&Branch=0',
              Icons.menu_book),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'ELO - E-Learning der OTH-Regensburg'
                  : 'ELO - E-Learning of the OTH Regensburg',
              'https://elearning.hs-regensburg.de/',
              Icons.view_list),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Ersti Guide'
                  : 'First semester Guide',
              'https://www.oth-regensburg.de/fileadmin/user_upload/Studienf___hrer_Regensburg_WS_2019.pdf',
              Icons.info_outline),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Familienbüro'
                  : 'Family Office',
              'https://www.oth-regensburg.de/studium/service-und-beratung/familienbuero.html',
              Icons.family_restroom),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Gesunde Hochschule'
                  : 'Healthy university',
              'https://www.oth-regensburg.de/en/our-university/organisation/verwaltung/gesunde-hochschule/gesund-studieren.html#c3509',
              Icons.local_hospital),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Hochschulführer für Studierende mit Behinderung/psychischer und chronischer Erkrankung'
                  : 'University Guide for Students with Disabilities/Mental and Chronic Illness.',
              'https://www.oth-regensburg.de/fileadmin/media/studium/service_und_beratung/chancengleichheit/pdf/2020_10_HS-Fuehrer_Handicap_Langfassung.pdf',
              Icons.accessible),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Informationen und Hilfe für pflegende Angehörige'
                  : 'Information and help for family caregivers',
              'https://www.oth-regensburg.de/de/studium/service-und-beratung/familienbuero/pflegende-angehoerige.html#panel-57034-3',
              Icons.medical_services),
          buildListTileForModuleHandBooks(context),
          buildListTile(
              'OTH Portal (HisInOne)',
              'https://hisinone-studium.oth-regensburg.de/qisserver/pages/cs/sys/portal/hisinoneStartPage.faces?chco=y',
              Icons.turned_in_outlined),
          buildListTile(
              'OTH Shop', 'https://oth-shop.de/', Icons.shopping_cart_sharp),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Prüfungsanmeldung - Noten (QIS)'
                  : 'Exam registration - Grades (QIS)',
              'https://qis.oth-regensburg.de/qisserver/rds?state=user&type=0&topitem=&breadCrumbSource=&topitem=functions',
              Icons.verified_rounded),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Prüfungsplan'
                  : 'Examination schedule',
              'https://java.fh-regensburg.de/ptp/index.xhtml',
              Icons.today_rounded),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Psychosoziale Beratung'
                  : 'Psychosocial counseling',
              'https://www.oth-regensburg.de/studium/service-und-beratung/allgemeine-studienberatung/psychosoziale-beratung.html',
              Icons.group_outlined),
          buildListTile(
              'Software - Office - Windows',
              'https://www.oth-regensburg.de/rechenzentrum/services-und-support/software/software-fuer-studierende.html',
              Icons.settings_system_daydream_sharp),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Studierendenvertretung (Stuv)'
                  : 'Student Council (Stuv)',
              'https://stuv.othr.de/',
              Icons.group_rounded),
          buildListTile(
              Provider.of<LanguagesService>(context).isGermanOn
                  ? 'Stundenplan (Web Untis)'
                  : 'Timetable (Web Untis',
              'https://kephiso.webuntis.com/WebUntis/?school=OTH-Regensburg#/basic/login',
              Icons.schedule),
          buildListTile(
              'Stuv Chat',
              'https://stuv.oth-regensburg.de/stud-chat/channel/welcome',
              Icons.chat_outlined),
          buildListTile(
              'URwalking - Campus Navigation',
              'https://urwalking.ur.de/navi/?dest=%5B156,6,Zentralbibliothek%5D&destlabel=Auskunft-Information&v=ur',
              Icons.directions_walk),
          buildListTile('Virtual Nanny', 'https://virtualnanny.de/home',
              Icons.child_care),
          buildListTile(
              'Webmail', 'https://exchange.hs-regensburg.de/owa/', Icons.email),
        ],
      ),
    );
  }

  Widget buildListTile(String name, String link, IconData icon) {
    return ListTile(
        leading: Icon(
          icon,
          size: 35.0,
        ),
        title: Text(name),
        onTap: () =>
            launchUrlString(link, mode: LaunchMode.externalApplication));
  }

  Widget buildListTileForModuleHandBooks(BuildContext context) {
    String link;
    String selectedFaculty =
        Provider.of<Config>(context, listen: false).getSelectedFaculty();

    linksToModuleHandBooks.forEach((key, value) {
      if (key == selectedFaculty) {
        link = value;
      }
    });

    if (link.isNotEmpty) {
      return buildListTile(
          "Modulhandbücher ($selectedFaculty)", link, Icons.view_module);
    }
    return const Text('');
  }
}
