import 'package:flutter/material.dart';
import 'package:oth_app/models/timetable/occurrence.dart';

class Subject {
  Subject({
    this.id,
    this.name,
    this.shortName,
    this.professor,
    this.color,
    this.generalNote,
    this.occurrences,
    this.faculty,
  });

  factory Subject.fromJson(Map<String, dynamic> data) => Subject(
        id: data['id'],
        name: data['name'],
        shortName: data['shortName'],
        professor: data['professor'],
        color: Color(data['color']),
        generalNote: data['generalNote'] ?? '',
        occurrences: List<dynamic>.from(data['occurrences'])
            .map<Occurrence>((occurrence) => Occurrence.fromJson(occurrence))
            .toList(),
        faculty: data['faculty'],
      );

  // changeable
  String id;
  String name;
  String shortName;
  String professor;
  Color color;
  String generalNote;
  List<Occurrence> occurrences;
  String faculty;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'shortName': shortName,
        'professor': professor,
        'color': color.value,
        'generalNote': generalNote,
        'occurrences': occurrences.map((o) => o.toMap()).toList(),
        'faculty': faculty,
      };
}
