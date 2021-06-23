import 'dart:ui';

class Candidate {
  int id;
  String firstName;
  String lastName;
  String course;
  int term;
  List<String> offices;
  List<String> goals;
  String motto;
  String faculty;

  Image image;

  bool isFavorite = false;

  Candidate(this.id, this.firstName, this.lastName, this.course, this.term,
      this.offices, this.goals, this.faculty,
      [this.motto]);

  Candidate.fromJson(Map<String, dynamic> data) {
    this.id = data["id"];
    this.firstName = data["firstName"];
    this.lastName = data["lastName"];
    this.course = data["course"];
    this.term = data["term"];
    this.offices = List.from(data["offices"]);
    this.goals = List.from(data['goals']);
    this.motto = data["motto"];
    this.faculty = data["faculty"];
    this.isFavorite = data["isFavorite"] == null ? false : data["isFavorite"];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "firstName": firstName,
        "lastName": lastName,
        "course": course,
        "term": term,
        "offices": offices,
        "goals": goals,
        "motto": motto,
        "faculty": faculty,
        "isFavorite": isFavorite == null ? false : isFavorite,
      };
}
