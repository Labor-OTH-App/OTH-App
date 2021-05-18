import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:oth_app/screens/info/acknowledgements_screen.dart';
import 'package:oth_app/screens/info/copyright_screen.dart';
import 'package:oth_app/screens/info/dsgvo_statement_screen.dart';
import 'package:oth_app/screens/info/useful_links_screen.dart';
import 'package:oth_app/screens/info/feedback_screen.dart';
import 'package:package_info/package_info.dart';

class InfoScreen extends StatelessWidget {
  static const routeName = "/info-screen";

  Widget _buildInfosEntry(String title, Color textColor, Color backgroundColor, Function onPressed) {
    return GestureDetector(
        child: Card(
          child: Center(
            heightFactor: 1.75,
            child: Text(
              title,
              style: TextStyle(color: textColor, fontSize: 20),
            ),
          ),
          color: backgroundColor,
        ),
        onTap: onPressed
    );
  }
  @override
  Widget build(BuildContext context) {
    var boxColor = Theme.of(context).primaryColor;
    var textColor = Theme.of(context).accentColor;

    Future<String> getVersionNumber() async {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    }

  return Scaffold(
        appBar: AppBar(
          title: Text("Infos"),
        ),
        body: Center(
          child: Container(
            height: MediaQuery.of(context).size.height * 0.85,
            width: MediaQuery.of(context).size.width * 0.9,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                SizedBox(height: 5,),
                _buildInfosEntry("Nützliche Links", textColor, boxColor, () => Navigator.of(context).pushNamed(UsefulLinksScreen.routeName)),
                SizedBox(height: 10,),
                _buildInfosEntry("Impressum", textColor, boxColor, () => Navigator.of(context).pushNamed(CopyrightScreen.routeName)),
                SizedBox(height: 10,),
                _buildInfosEntry("Datenschutzerklärung", textColor, boxColor, () => Navigator.of(context).pushNamed(DsgvoStatementScreen.routeName)),
                SizedBox(height: 10,),
                _buildInfosEntry("Danksagungen", textColor, boxColor, () => Navigator.of(context).pushNamed(AcknowledgementsScreen.routeName)),
                //SizedBox(height: 10,),
                Divider(color: Colors.black54, thickness: 4, indent: 20, endIndent: 20),
                _buildInfosEntry("Feedback geben", textColor, boxColor, () => Navigator.of(context).pushNamed(FeedbackScreen.routeName)),
                FutureBuilder(
                  future: getVersionNumber(),
                  builder: (BuildContext context, AsyncSnapshot<String> snapshot) =>
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: MaterialButton(
                        onPressed: () => {},
                        child: Text(
                          snapshot.hasData ? 'Version ${snapshot.data}' : "Loading ...",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black38,),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }

}