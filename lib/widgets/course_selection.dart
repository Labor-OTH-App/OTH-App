/*import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/config.dart';


class CourseSelection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var config = Provider.of<Config>(context);

    // Todo: Move somewhere else, since that has to make an http request later
    // and will thus call notify listeners, which would call an infinite loop
    config.loadCourses();

    var deviceHeight = MediaQuery.of(context).size.height;

    return Column(
      children: <Widget>[
        const Text("Wähle deine Kurse", style: TextStyle(fontSize: 25),),
        Container(
          height: deviceHeight * 0.65,
          child: ListView.builder(
            itemCount: config.courses.length,
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black12,),
                  color: config.getSelectedCourses().contains(config.courses[index]) ? Colors.blue : null,
                ),
                margin: EdgeInsets.symmetric(vertical: 5),
                child: ListTile(
                  title: Text(config.courses[index]),
                  onTap: () {
                    if (config.getSelectedCourses().contains(config.courses[index])) {
                      config.removeSelectedCourse(config.courses[index]);
                    }
                    else {
                      config.addSelectedCourse(config.courses[index]);
                    }
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}*/
