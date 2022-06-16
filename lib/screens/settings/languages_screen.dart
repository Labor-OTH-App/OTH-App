import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/languages_service.dart';
import '../../widgets/languages_button.dart';

class LanguagesScreen extends StatelessWidget {
  const LanguagesScreen({Key key}) : super(key: key);
  static const routeName = "/languages-screen";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
        title: Provider.of<LanguagesService>(context).isGermanOn ? const Text("Sprachen"): const Text("Languages"),
    ),
    body: Material(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Provider.of<LanguagesService>(context).isGermanOn ? const Text("Sprache wählen: "): const Text("Select language: "),
                  const SizedBox(width: 15),
                  const LanguagesSwitcher()
      ],
        ),
            ),


      ),
    
    );
  }
}


