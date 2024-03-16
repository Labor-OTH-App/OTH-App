import 'package:flutter/material.dart';
import 'package:oth_app/models/meta/professor.dart';
import 'package:oth_app/models/meta/semester.dart';
import 'package:oth_app/models/news_feed/feed.dart';

class Faculty {
  Faculty({
    this.name,
    this.identifier,
    this.feeds,
    this.selectedInFeed,
    this.color,
    this.semesters,
    this.professors,
  });

  factory Faculty.fromJson(Map<String, dynamic> data) => Faculty(
        name: data['name'],
        identifier: data['identifier'],
        feeds: data['feeds'] != null
            ? List<dynamic>.from(data['feeds'])
                .map<Feed>((feed) => Feed.fromJson(feed))
                .toList()
            : null,
        selectedInFeed: data['selectedInFeed'] ?? false,
        color: data['color'] != null
            ? Color(int.parse('0xff${data['color']}'))
            : null,
        semesters: data['semesters'] != null
            ? List<dynamic>.from(data['semesters'])
                .map<Semester>((semester) => Semester.fromJson(semester))
                .toList()
            : null,
        professors: data['lecturer'] != null
            ? List<dynamic>.from(data['lecturer'])
                .map<Professor>((professor) => Professor.fromJson(professor))
                .toList()
            : null,
      );

  final String name;
  final String identifier;
  final List<Feed> feeds;
  final Color color;

  // changeable
  bool selectedInFeed;
  List<Semester> semesters;
  List<Professor> professors;

  Map<String, dynamic> toMap() => {
        'name': name,
        'identifier': identifier,
        'feeds': feeds?.map((feed) => feed.toMap())?.toList(),
        'selectedInFeed': selectedInFeed,
        'color': color?.toString()?.substring(10, color.toString().length - 1),
        'semesters': semesters?.map((semester) => semester.toMap())?.toList(),
        'lecturer': professors?.map((professor) => professor.toMap())?.toList(),
      };
}
