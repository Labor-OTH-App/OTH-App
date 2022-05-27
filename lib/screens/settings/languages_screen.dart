import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/languages_service.dart';

class LanguagesScreen extends StatelessWidget {
  const LanguagesScreen({Key key}) : super(key: key);
  static const routeName = "/languages-screen";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
        title: Provider.of<LanguagesService>(context).isGermanOn ? Text("Sprachen"): Text("Languages"),
    ),
    body: Material(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Provider.of<LanguagesService>(context).isGermanOn ? Text("Sprache wählen"): Text("Select language"),
        SizedBox(width: 15),

Switch(value: Provider.of<LanguagesService>(context).isGermanOn, onChanged: (value){
Provider.of<LanguagesService>(context, listen: false).changeLanguages();
})
      ],
        ),
      ),
    
    );
  }
}


