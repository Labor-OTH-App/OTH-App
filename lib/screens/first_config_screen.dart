import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/config.dart';
import '../widgets/faculty_selection.dart';
import '../main.dart';


class FirstConfigScreen extends StatefulWidget {
  static const routeName = "/first-config-screen";

  final bool redo;

  FirstConfigScreen({Key key, this.redo = false}) : super(key: key);

  @override
  _FirstConfigScreenState createState() => _FirstConfigScreenState();
}

class _FirstConfigScreenState extends State<FirstConfigScreen> {
  bool localRedo;

  void _showAlertDialog(BuildContext context, String title, String description) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(description, textAlign: TextAlign.justify,),
          actions: <Widget>[
            FlatButton(
              child: Text("Ok"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            )
          ],
        );
      }
    );
  }


  @override
  Widget build(BuildContext context) {
    var deviceWidth = MediaQuery.of(context).size.width;

    localRedo = widget.redo;

    if (!widget.redo) {
      Future.delayed(Duration(seconds: 1), () {
        var title = "Liebe Kommilitonin,\nLieber Kommilitone,";
        var description = ("dies ist unsere OTH-App, von Studierenden für Studierende. "
                           "Wir arbeiten kontinuierlich an weiteren Funktionen und Verbesserungen "
                           "damit du deinen Studienalltag bestmöglichst meistern und genießen kannst. "
                           "Unser unendlicher Dank gilt außerdem allen EntwicklerInnen und UnterstützerInnen!\n\n"
                           "Viel Spaß mit der App wünscht dir,\n"
                           "deine Studierendenvertretung");
        _showAlertDialog(context, title, description);
      });
      localRedo = true;
    }

    return Scaffold(
      body: Container(
        margin: EdgeInsets.only(top: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              "assets/images/othr_logo.png",
              height: 250,
              width: 250,
            ),
            Container(
              width: deviceWidth * 0.7,
              child: FacultySelection(),
              margin: EdgeInsets.symmetric(vertical: 45),
            ),
            Consumer<Config>(
              builder: (ctx, config, _) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).accentColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          offset: new Offset(0.0, 5.0),
                          blurRadius: 5.0,
                        ),
                      ],
                    ),
                    height: 65,
                    width: 65,
                    child: IconButton(
                      icon: Image.asset("assets/icons/enter.png"),
                      iconSize: 35,
                      onPressed: () {
                        if (config.getSelectedFaculty() == null) {
                          var title = "Fehler";
                          var description = "Bitte wählen sie eine Fakultät!";
                          _showAlertDialog(context, title, description);
                        }
                        else {
                          config.storeConfigData();
                          Navigator.of(context).pushNamedAndRemoveUntil(HomeScreen.routeName, (Route<dynamic> route) => false);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
