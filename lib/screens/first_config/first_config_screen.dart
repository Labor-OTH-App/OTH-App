import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_event.dart';
import 'package:oth_app/helpers/data_helper.dart';
import 'package:provider/provider.dart';

import 'package:oth_app/providers/config.dart';
import 'package:oth_app/widgets/faculty_selection.dart';
import 'package:oth_app/main.dart';

import '../../services/languages_service.dart';
import '../../widgets/languages_button.dart';

class FirstConfigScreen extends StatefulWidget {
  static const routeName = "/first-config-screen";

  const FirstConfigScreen({Key key}) : super(key: key);

  @override
  _FirstConfigScreenState createState() => _FirstConfigScreenState();
}

class _FirstConfigScreenState extends State<FirstConfigScreen> {
  String _newFaculty;

  void _setNewFaculty(String newFaculty) {
    setState(() {
      _newFaculty = newFaculty;
    });
  }

  void _showAlertDialog(
      BuildContext context, String title, String description) {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(title),
            content: Text(
              description,
            ),
            actions: <Widget>[
              TextButton(
                child: const Text("Ok"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              )
            ],
          );
        });
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), () {
      var title = Provider.of<LanguagesService>(context).isGermanOn ? "Liebe Kommilitonin,\nLieber Kommilitone," : "Dear fellow student,";
      var description = (Provider.of<LanguagesService>(context).isGermanOn ? "dies ist unsere OTH-App, von Studierenden für Studierende. "
          "Wir arbeiten kontinuierlich an weiteren Funktionen und Verbesserungen "
          "damit du deinen Studienalltag bestmöglichst meistern und genießen kannst. "
          "Unser unendlicher Dank gilt außerdem allen Entwickler:innen und Unterstützer:innen!\n\n"
          "Viel Spaß mit der App wünscht dir,\n"
          "deine Studierendenvertretung" :"this is our OTH app, by students for students. We are continuously working on further functions and improvements so that you can master and enjoy your everyday study life in the best possible way. We would also like to thank all developers and supporters!\nHave fun with the app,\nyour student council");
      _showAlertDialog(context, title, description);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: const EdgeInsets.only(top: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset("assets/images/othr_logo.png",
                height: 250, width: 250, semanticLabel: "OTH Logo"),
            FacultySelection(
                newFaculty: _newFaculty, setNewFaculty: _setNewFaculty),
            const SizedBox(height: 45),
            const LanguagesSwitcher(),
            const SizedBox(height: 45),
            Consumer<Config>(
              builder: (ctx, config, _) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.secondary,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          offset: Offset(0.0, 5.0),
                          blurRadius: 5.0,
                        ),
                      ],
                    ),
                    height: 65,
                    width: 65,
                    child: IconButton(
                      icon: Image.asset("assets/icons/enter.png"),
                      iconSize: 35,
                      tooltip: "Weiter",
                      onPressed: () async {
                        if (_newFaculty == null) {
                          var title = Provider.of<LanguagesService>(context).isGermanOn ? "Fehler" : "Error";
                          var description = Provider.of<LanguagesService>(context).isGermanOn ? "Bitte wähle eine Fakultät!" : "Please select a faculty!";
                          _showAlertDialog(context, title, description);
                        } else {
                          await config.storeConfigData(_newFaculty);
                          BlocProvider.of<LectureBloc>(context)
                              .add(UpdateLecture());
                          DataHelper.loadSelectedFacultyDetails(context);
                          Navigator.of(context).pushNamedAndRemoveUntil(
                              HomeScreen.routeName,
                              (Route<dynamic> route) => false);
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
