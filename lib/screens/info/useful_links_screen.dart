
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UsefulLinksScreen extends StatelessWidget {
  static const routeName = "/useful-links-screen";

  Widget buildListTile(String name, String link, IconData icon) {
    return ListTile(
        leading: Icon(
          icon,
          size: 35.0,
        ),
        title: Text(name),
        onTap: () => launch(link)
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text("NÜTZLICHE LINKS"),
        ),
      body: ListView(
      //itemCount: length,
        children: [
          buildListTile('OTH Portal', 'https://hisinone-studium.oth-regensburg.de/qisserver/pages/cs/sys/portal/hisinoneStartPage.faces?chco=y', Icons.turned_in_outlined ),
          buildListTile('Stundenplan - Web Untis', 'https://kephiso.webuntis.com/WebUntis/?school=OTH-Regensburg#/basic/login',Icons.schedule),
          buildListTile('Grips', 'https://elearning.uni-regensburg.de/course/index.php?categoryid=892',Icons.view_list ),
          buildListTile('Prüfungsanmeldung - Noten', 'https://qis.oth-regensburg.de/qisserver/rds?state=user&type=0&topitem=&breadCrumbSource=&topitem=functions', Icons.verified_rounded),
          buildListTile('Prüfungsplan', 'https://java.fh-regensburg.de/ptp/view/login/login.jsf', Icons.today_rounded),
          buildListTile('Bibliothek Katalog', 'https://www.regensburger-katalog.de/TouchPoint/start.do?Language=de&View=ubr&Branch=0', Icons.menu_book),
          buildListTile('Software -Office - Windows)', 'https://www.oth-regensburg.de/rechenzentrum/services-und-support/software/software-fuer-studierende.html', Icons.settings_system_daydream_sharp),
          buildListTile('Stuv Chat', 'https://stuv.oth-regensburg.de/stud-chat/channel/welcome', Icons.chat_outlined),
          buildListTile('OTH Shop', 'https://oth-shop.de/', Icons.shopping_cart_sharp),
          buildListTile('Ersti Guide', 'https://www.oth-regensburg.de/fileadmin/user_upload/Studienf___hrer_Regensburg_WS_2019.pdf', Icons.info_outline),
          buildListTile('Alumni', 'https://his.othr.de/qisserver/pages/cs/sys/portal/hisinoneStartPage.faces?chco=y', Icons.school),
          buildListTile('Virtual Nanny', 'https://virtualnanny.de/home', Icons.child_care),



        ],
    ),

    );
  }

}