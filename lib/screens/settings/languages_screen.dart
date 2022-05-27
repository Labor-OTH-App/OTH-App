import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class LanguagesScreen extends StatelessWidget {
  const LanguagesScreen({Key key}) : super(key: key);
  static const routeName = "/languages-screen";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
        title: const Text("Sprachen"),
    ),
    body: Material(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text("Sprache wählen"),
        SizedBox(width: 15),
Switch(value: true, onChanged: (value){})
      ],
        ),
      ),
    
    );
  }
}


