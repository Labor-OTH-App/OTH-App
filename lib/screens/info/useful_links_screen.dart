import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';

class UsefulLinksScreen extends StatelessWidget {
  const UsefulLinksScreen({Key key}) : super(key: key);

  static const routeName = '/useful-links-screen';
  static const Map<String, String> linksToModuleHandBooks = {
    'ANK': 'https://natur-kulturwissenschaften.oth-regensburg.de/studium#c7299',
    'ARC':
        'https://architektur.oth-regensburg.de/studium/studierende/katalog-der-modulhandbuecher',
    'BAU': 'https://bauingenieurwesen.oth-regensburg.de/studium',
    'BW': 'https://betriebswirtschaft.oth-regensburg.de/studium',
    'EI': 'https://elektro-informationstechnik.oth-regensburg.de/studium',
    'MB': 'https://maschinenbau.oth-regensburg.de/',
    'ASG': 'https://sozial-gesundheitswissenschaften.oth-regensburg.de/studium',
    'IM': 'https://informatik-mathematik.oth-regensburg.de/studium#c15930',
    'AL': '',
    'EXT': ''
  };

  Widget _buildDivider(String title, BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          title,
          style: TextStyle(
            fontSize: Theme.of(context).textTheme.titleLarge.fontSize,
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
    var link = '';
    final selectedFaculty =
        Provider.of<Config>(context, listen: false).getSelectedFaculty();

    linksToModuleHandBooks.forEach((key, value) {
      if (key == selectedFaculty) {
        link = value;
      }
    });

    if (link.isEmpty == false) {
      return _buildListTile(
        '${loc.useful_links_btn_faculty_modules} ($selectedFaculty)',
        link,
        Icons.view_module,
      );
    }

    return const Text('');
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.useful_links_title.toUpperCase()),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: ListTile.divideTiles(
          context: context,
          tiles: <Widget>[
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
            _buildListTile(
              loc.useful_links_btn_opening_hours,
              'https://www.oth-regensburg.de/die-oth/termine-und-oeffnungszeiten/',
              Icons.calendar_today,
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
              'https://www.oth-regensburg.de/die-oth/einrichtungen/allgemeine-studienberatung',
              Icons.question_answer_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_first_semester_guide,
              'https://stuv.othr.de/dein-studienguide/',
              Icons.info_outline,
            ),
            _buildDivider(loc.useful_links_divider_libraries, context),
            _buildListTile(
              loc.useful_links_btn_library,
              'https://bibliothek.oth-regensburg.de/',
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
              'https://www.oth-regensburg.de/die-oth/einrichtungen/rechenzentrum/software-und-lizenzen/software-fuer-studierende',
              Icons.settings_system_daydream_sharp,
            ),
            _buildDivider(loc.useful_links_divider_other, context),
            _buildListTile(
              loc.useful_links_btn_international_office,
              'https://www.oth-regensburg.de/studieren/international',
              Icons.local_airport_sharp,
            ),
            _buildListTile(
              loc.useful_links_btn_alumni,
              'https://alumni.oth-regensburg.de/',
              Icons.school,
            ),
            _buildListTile(
              loc.useful_links_btn_sexual_harassment,
              'https://www.oth-regensburg.de/die-oth/einrichtungen/gleichstellung-und-vielfalt/diskriminierung-und-sexuelle-belaestigung',
              Icons.group_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_family_office,
              'https://www.oth-regensburg.de/die-oth/einrichtungen/allgemeine-studienberatung/familienbuero',
              Icons.family_restroom,
            ),
            _buildListTile(
              loc.useful_links_btn_healthy_university,
              'https://www.oth-regensburg.de/die-oth/einrichtungen/gesunde-hochschule',
              Icons.local_hospital,
            ),
            _buildListTile(
              loc.useful_links_btn_disability_guide,
              'https://www.oth-regensburg.de/fileadmin/Bereiche/Abteilung_Studium/Im_Studium/ASB_und_ACS/Hochschulfuehrer-Studieren-mit-Behinderung_September_2022.pdf',
              Icons.accessible,
            ),
            _buildListTile(
              loc.useful_links_btn_family_caregivers,
              'https://www.oth-regensburg.de/die-oth/einrichtungen/allgemeine-studienberatung/familienbuero/pflegende-angehoerige',
              Icons.medical_services,
            ),
            _buildListTile(
              loc.useful_links_btn_shop,
              'https://oth-shop.de/',
              Icons.shopping_cart_sharp,
            ),
            _buildListTile(
              loc.useful_links_btn_psychosocial_counseling,
              'https://www.oth-regensburg.de/die-oth/einrichtungen/allgemeine-studienberatung/psychosoziale-beratung',
              Icons.group_outlined,
            ),
            _buildListTile(
              loc.useful_links_btn_student_council,
              'https://stuv.othr.de/',
              Icons.group_rounded,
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
}
