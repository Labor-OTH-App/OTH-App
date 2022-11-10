import 'package:flutter/material.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
    AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.useful_links_title),
      ),
      body: ListView(
        children: [
          buildListTile(
              loc.useful_links_btn_international_office,
              'https://www.oth-regensburg.de/international.html',
              Icons.local_airport_sharp),
          buildListTile(
              loc.useful_links_btn_general_study_counseling,
              'https://www.oth-regensburg.de/studium/service-und-beratung/allgemeine-studienberatung.html',
              Icons.question_answer_outlined),
          buildListTile(
              loc.useful_links_btn_general_surveys,
              'https://elearning.uni-regensburg.de/enrol/index.php?id=32438',
              Icons.poll_outlined),
          buildListTile(
              loc.useful_links_btn_alumni,
              'https://his.othr.de/qisserver/pages/cs/sys/portal/hisinoneStartPage.faces?chco=y',
              Icons.school),
          buildListTile(
              loc.useful_links_btn_sexual_harassment,
              'https://www.oth-regensburg.de/studium/service-und-beratung/gender-und-diversity/sexuelle-belaestigung-und-diskriminierung.html#panel-19429-0',
              Icons.group_outlined),
          buildListTile(
              loc.useful_links_btn_library,
              'https://www.oth-regensburg.de/hochschule/einrichtungen/hochschulbibliothek.html',
              Icons.library_books),
          buildListTile(
              loc.useful_links_btn_connecta,
              'https://connecta-regensburg.de/downloads/',
              Icons.calendar_month),
          buildListTile(loc.useful_links_btn_elo,
              'https://elearning.hs-regensburg.de/', Icons.view_list),
          buildListTile(
              loc.useful_links_btn_first_semester_guide,
              'https://www.oth-regensburg.de/fileadmin/user_upload/Studienf___hrer_Regensburg_WS_2019.pdf',
              Icons.info_outline),
          buildListTile(
              loc.useful_links_btn_family_office,
              'https://www.oth-regensburg.de/studium/service-und-beratung/familienbuero.html',
              Icons.family_restroom),
          buildListTile(
              loc.useful_links_btn_healthy_university,
              'https://www.oth-regensburg.de/en/our-university/organisation/verwaltung/gesunde-hochschule/gesund-studieren.html#c3509',
              Icons.local_hospital),
          buildListTile(
              loc.useful_links_btn_disability_guide,
              'https://www.oth-regensburg.de/fileadmin/media/studium/service_und_beratung/chancengleichheit/pdf/2020_10_HS-Fuehrer_Handicap_Langfassung.pdf',
              Icons.accessible),
          buildListTile(
              loc.useful_links_btn_family_caregivers,
              'https://www.oth-regensburg.de/de/studium/service-und-beratung/familienbuero/pflegende-angehoerige.html#panel-57034-3',
              Icons.medical_services),
          buildListTileForModuleHandBooks(loc, context),
          buildListTile(
              loc.useful_links_btn_hisinone,
              'https://hisinone-studium.oth-regensburg.de/qisserver/pages/cs/sys/portal/hisinoneStartPage.faces?chco=y',
              Icons.turned_in_outlined),
          buildListTile(loc.useful_links_btn_shop, 'https://oth-shop.de/',
              Icons.shopping_cart_sharp),
          buildListTile(
              loc.useful_links_btn_exam_registration,
              'https://qis.oth-regensburg.de/qisserver/rds?state=user&type=0&topitem=&breadCrumbSource=&topitem=functions',
              Icons.verified_rounded),
          buildListTile(
              loc.useful_links_btn_examination_schedule,
              'https://java.fh-regensburg.de/ptp/index.xhtml',
              Icons.today_rounded),
          buildListTile(
              loc.useful_links_btn_psychosocial_counseling,
              'https://www.oth-regensburg.de/studium/service-und-beratung/allgemeine-studienberatung/psychosoziale-beratung.html',
              Icons.group_outlined),
          buildListTile(
              loc.useful_links_btn_regensburg_library_catalog,
              'https://www.regensburger-katalog.de/TouchPoint/start.do?Language=de&View=ubr&Branch=0',
              Icons.menu_book),
          buildListTile(
              loc.useful_links_btn_software_for_students,
              'https://www.oth-regensburg.de/rechenzentrum/services-und-support/software/software-fuer-studierende.html',
              Icons.settings_system_daydream_sharp),
          buildListTile(loc.useful_links_btn_student_council,
              'https://stuv.othr.de/', Icons.group_rounded),
          buildListTile(
              loc.useful_links_btn_timetable,
              'https://kephiso.webuntis.com/WebUntis/?school=OTH-Regensburg#/basic/login',
              Icons.schedule),
          buildListTile(
              loc.useful_links_btn_stuv_chat,
              'https://stuv.oth-regensburg.de/stud-chat/channel/welcome',
              Icons.chat_outlined),
          buildListTile(
              loc.useful_links_btn_stuv_chat,
              'https://urwalking.ur.de/navi/?dest=%5B156,6,Zentralbibliothek%5D&destlabel=Auskunft-Information&v=ur',
              Icons.directions_walk),
          buildListTile(loc.useful_links_btn_stuv_chat,
              'https://virtualnanny.de/home', Icons.child_care),
          buildListTile(loc.useful_links_btn_webmail,
              'https://exchange.hs-regensburg.de/owa/', Icons.email),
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

  Widget buildListTileForModuleHandBooks(
      AppLocalizations loc, BuildContext context) {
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
          "${loc.useful_links_btn_faculty_modules} ($selectedFaculty)",
          link,
          Icons.view_module);
    }
    return const Text('');
  }
}
