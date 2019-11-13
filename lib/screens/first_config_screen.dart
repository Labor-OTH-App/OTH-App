import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/config.dart';
import '../widgets/faculty_selection.dart';
import '../widgets/course_selection.dart';
import '../main.dart';


class FirstConfigScreen extends StatefulWidget {
  @override
  _FirstConfigScreenState createState() => _FirstConfigScreenState();
}

class _FirstConfigScreenState extends State<FirstConfigScreen> {
  var isFaculty = true;

  @override
  Widget build(BuildContext context) {
    var deviceHeight = MediaQuery.of(context).size.height;
    var deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
        body: Container(
          margin: EdgeInsets.only(top: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              Container(
                height: deviceHeight * 0.7,
                width: deviceWidth * 0.8,
                margin: EdgeInsets.symmetric(horizontal: 40),
                child: isFaculty ? FacultySelection() : CourseSelection(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  RaisedButton(
                    child: Text("Überspringen"),
                    onPressed: () {},
                    color: Colors.white,
                  ),
                  SizedBox(width: 10),
                  Consumer<Config>(
                    builder: (ctx, config, _) => RaisedButton(
                      child: Text("Bestätigen"),
                      onPressed: () {
                        if (isFaculty) {
                          setState(() {
                            isFaculty = false;
                          });
                        }
                        else {
                          config.storeConfigData();
                          Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
                        }
                      },
                      color: Colors.white,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
    );
  }
}
