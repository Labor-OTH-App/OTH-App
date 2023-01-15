import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';

class UsefulLinksScreen extends StatelessWidget {
  static const routeName = '/useful-links-screen';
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
    final AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.useful_links_title.toUpperCase()),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: ListTile.divideTiles(
          context: context,
          tiles: [
            _buildDivider(loc.useful_links_divider_common, context),
            _buildListTile(
              loc.useful_links_btn_webmail,
              'https://exchange.hs-regensburg.de/owa/',
              Icons.email,
            ),
            _buildListTile(
              loc.useful_links_btn_timetable,
              'https://kephiso.webuntis.com/WebUntis/?school=OTH-Regensburg#/basic/login',
              Icons.schedule,
            ),
            _buildListTile(
              loc.useful_links_btn_elo,
              'https://elearning.hs-regensburg.de/',
              Icons.view_list,
            ),
            _buildListTileForModuleHandBooks(loc, context),
            _buildDivider(loc.useful_links_divider_study_organization, context),
            _buildListTile(
              loc.useful_links_btn_hisinone,
              'https://hisinone-studium.oth-regensburg.de/qisserver/pages/cs/sys/portal/hisinoneStartPage.faces?chco=y',
              Icons.turned_in_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_examination_schedule,
              'https://java.fh-regensburg.de/ptp/index.xhtml',
              Icons.today_rounded,
            ),
            _buildListTile(
              loc.useful_links_btn_general_study_counseling,
              'https://www.oth-regensburg.de/studium/service-und-beratung/allgemeine-studienberatung.html',
              Icons.question_answer_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_first_semester_guide,
              'https://www.oth-regensburg.de/fileadmin/user_upload/Studienf___hrer_Regensburg_WS_2019.pdf',
              Icons.info_outline,
            ),
            _buildDivider(loc.useful_links_divider_libraries, context),
            _buildListTile(
              loc.useful_links_btn_library,
              'https://www.oth-regensburg.de/hochschule/einrichtungen/hochschulbibliothek.html',
              Icons.library_books,
            ),
            _buildListTile(
              loc.useful_links_btn_regensburg_library_catalog,
              'https://www.regensburger-katalog.de/TouchPoint/start.do?Language=de&View=ubr&Branch=0',
              Icons.menu_book,
            ),
            _buildDivider(loc.useful_links_divider_offers, context),
            _buildListTile(
              loc.useful_links_btn_unidays,
              'https://www.myunidays.com/',
              Icons.shopping_bag_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_studentbeans,
              'https://www.studentbeans.com/',
              Icons.shopping_bag_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_iamstudent,
              'https://www.iamstudent.de/',
              Icons.shopping_bag_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_software_for_students,
              'https://www.oth-regensburg.de/rechenzentrum/services-und-support/software/software-fuer-studierende.html',
              Icons.settings_system_daydream_sharp,
            ),
            _buildDivider(loc.useful_links_divider_other, context),
            _buildListTile(
              loc.useful_links_btn_international_office,
              'https://www.oth-regensburg.de/international.html',
              Icons.local_airport_sharp,
            ),
            _buildListTile(
              loc.useful_links_btn_alumni,
              'https://his.othr.de/qisserver/pages/cs/sys/portal/hisinoneStartPage.faces?chco=y',
              Icons.school,
            ),
            _buildListTile(
              loc.useful_links_btn_sexual_harassment,
              'https://www.oth-regensburg.de/studium/service-und-beratung/gender-und-diversity/sexuelle-belaestigung-und-diskriminierung.html#panel-19429-0',
              Icons.group_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_family_office,
              'https://www.oth-regensburg.de/studium/service-und-beratung/familienbuero.html',
              Icons.family_restroom,
            ),
            _buildListTile(
              loc.useful_links_btn_healthy_university,
              'https://www.oth-regensburg.de/en/our-university/organisation/verwaltung/gesunde-hochschule/gesund-studieren.html#c3509',
              Icons.local_hospital,
            ),
            _buildListTile(
              loc.useful_links_btn_disability_guide,
              'https://www.oth-regensburg.de/fileadmin/media/studium/service_und_beratung/chancengleichheit/pdf/2020_10_HS-Fuehrer_Handicap_Langfassung.pdf',
              Icons.accessible,
            ),
            _buildListTile(
              loc.useful_links_btn_family_caregivers,
              'https://www.oth-regensburg.de/de/studium/service-und-beratung/familienbuero/pflegende-angehoerige.html#panel-57034-3',
              Icons.medical_services,
            ),
            _buildListTile(
              loc.useful_links_btn_shop,
              'https://oth-shop.de/',
              Icons.shopping_cart_sharp,
            ),
            _buildListTile(
              loc.useful_links_btn_psychosocial_counseling,
              'https://www.oth-regensburg.de/studium/service-und-beratung/allgemeine-studienberatung/psychosoziale-beratung.html',
              Icons.group_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_student_council,
              'https://stuv.othr.de/',
              Icons.group_rounded,
            ),
            _buildListTile(
              loc.useful_links_btn_stuv_chat,
              'https://stuv.oth-regensburg.de/stud-chat/channel/welcome',
              Icons.chat_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_urwalking,
              'https://urwalking.ur.de/navi/?dest=%5B156,6,Zentralbibliothek%5D&destlabel=Auskunft-Information&v=ur',
              Icons.directions_walk,
            ),
            _buildListTile(
              loc.useful_links_btn_societies,
              'https://stuv.othr.de/dein-studienguide/studentische-vereine-und-hochschulgruppen/',
              Icons.groups,
            ),
            _buildListTile(
              loc.useful_links_btn_virtual_nanny,
              'https://virtualnanny.de/home',
              Icons.child_care,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(String title, BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          title,
          style: TextStyle(
            fontSize: Theme.of(context).textTheme.headline6.fontSize,
            color: Theme.of(context).primaryColor,
          ),
        ),
      );

  Widget _buildListTile(String name, String link, IconData icon) => ListTile(
        leading: Icon(icon, size: 35),
        title: Text(name),
        onTap: () async =>
            launchUrlString(link, mode: LaunchMode.externalApplication),
      );

  Widget _buildListTileForModuleHandBooks(
    AppLocalizations loc,
    BuildContext context,
  ) {
    String link;
    final String selectedFaculty =
        Provider.of<Config>(context, listen: false).getSelectedFaculty();

    linksToModuleHandBooks.forEach((key, value) {
      if (key == selectedFaculty) {
        link = value;
      }
    });

    if (link.isNotEmpty) {
      return _buildListTile(
        '${loc.useful_links_btn_faculty_modules} ($selectedFaculty)',
        link,
        Icons.view_module,
      );
    }
    return const Text('');
  }
}
