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

  Candidate(
    this.id,
    this.firstName,
    this.lastName,
    this.course,
    this.term,
    this.offices,
    this.goals,
    this.faculty, [
    this.motto,
  ]);

  Candidate.fromJson(Map<String, dynamic> data) {
    id = data['id'];
    firstName = data['firstName'];
    lastName = data['lastName'];
    course = data['course'];
    term = data['term'];
    offices = List.from(data['offices']);
    goals = List.from(data['goals']);
    motto = data['motto'];
    faculty = data['faculty'];
    isFavorite = data['isFavorite'] ?? false;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'course': course,
        'term': term,
        'offices': offices,
        'goals': goals,
        'motto': motto,
        'faculty': faculty,
        'isFavorite': isFavorite ?? false,
      };
}
