import 'package:flutter/material.dart';
import 'package:oth_app/models/timetable/occurrence.dart';

class Subject {
  String id;
  String name;
  String shortName;
  String professor;
  Color color;
  String generalNote;
  List<Occurrence> occurrences;

  Subject(
      {this.id,
      this.name,
      this.shortName,
      this.professor,
      this.color,
      this.generalNote,
      this.occurrences});

  Subject.fromJson(Map<String, dynamic> data) {
    this.id = data["id"];
    this.name = data["name"];
    this.shortName = data["shortName"];
    this.professor = data["professor"];
    this.color = Color(data["color"]);
    this.generalNote = data["generalNote"] ?? "";
    this.occurrences = data["occurrences"]
        .map<Occurrence>((occurrence) => Occurrence.fromJson(occurrence))
        .toList();
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "shortName": shortName,
        "professor": professor,
        "color": color.value,
        "generalNote": generalNote,
        "occurrences": occurrences.map((o) => o.toMap()).toList(),
      };
}
