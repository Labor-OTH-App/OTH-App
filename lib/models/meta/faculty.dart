import 'package:flutter/material.dart';
import 'package:oth_app/models/meta/professor.dart';
import 'package:oth_app/models/meta/semester.dart';
import 'package:oth_app/models/news_feed/feed.dart';

class Faculty {
  String name;
  String identifier;
  List<Feed> feeds;
  bool selectedInFeed;
  Color color;
  List<Semester> semesters;
  List<Professor> professors;

  Faculty(
      {this.name,
      this.identifier,
      this.feeds,
      this.selectedInFeed,
      this.color,
      this.semesters,
      this.professors});

  Faculty.fromJson(Map<String, dynamic> data) {
    name = data["name"];
    identifier = data["identifier"];
    feeds =
        data["feeds"].map<Feed>((feed) => Feed.fromJson(feed)).toList();
    selectedInFeed = data["selectedInFeed"] ?? false;
    color = data["color"] != null
        ? Color(int.parse("0xff" + data["color"].toString()))
        : null;
    semesters = data["semesters"]
        ?.map<Semester>((semester) => Semester.fromJson(semester))
        ?.toList();
    professors = data["lecturer"]
        ?.map<Professor>((professor) => Professor.fromJson(professor))
        ?.toList();
  }

  Map<String, dynamic> toMap() => {
        "name": name,
        "identifier": identifier,
        "feeds": feeds.map((feed) => feed.toMap()).toList(),
        "selectedInFeed": selectedInFeed,
        "color": color != null
            ? color.toString().substring(10, color.toString().length - 1)
            : null,
        "semesters": semesters?.map((semester) => semester.toMap())?.toList(),
        "lecturer": professors?.map((professor) => professor.toMap())?.toList(),
      };
}
