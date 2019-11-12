import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/config.dart';


class CourseSelection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var config = Provider.of<Config>(context);
    config.loadCourses();

    return ListView.builder(
      itemCount: config.courses.length,
      itemBuilder: (context, index) {
        return Column(
          children: <Widget>[
            Container(
              color: config.getSelectedCourses().contains(config.courses[index]) ? Colors.blue : null,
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
            ),
            Divider(),
          ],
        );
      },
    );
  }
}
