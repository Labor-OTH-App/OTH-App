import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/config.dart';
import '../Widgets/faculty_selection.dart';


class FirstConfigScreen extends StatefulWidget {
  @override
  _FirstConfigScreenState createState() => _FirstConfigScreenState();
}

class _FirstConfigScreenState extends State<FirstConfigScreen> {
  var isFaculty = true;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: Config(),
      child: Scaffold(
        body: Container(
          margin: EdgeInsets.only(top: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              FacultySelection(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  RaisedButton(
                    child: Text("Überspringen"),
                    onPressed: () {},
                    color: Colors.white,
                  ),
                  SizedBox(width: 10),
                  RaisedButton(
                    child: Text("Bestätigen"),
                    onPressed: () {},
                    color: Colors.white,
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
