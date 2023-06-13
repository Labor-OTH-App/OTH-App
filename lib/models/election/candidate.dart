import 'dart:ui';

class Candidate {
  Candidate({
    this.id,
    this.firstName,
    this.lastName,
    this.course,
    this.term,
    this.offices,
    this.goals,
    this.faculty,
    this.image,
    this.motto,
    this.isFavorite,
  });

  factory Candidate.fromJson(Map<String, dynamic> data) => Candidate(
        id: data['id'],
        firstName: data['firstName'],
        lastName: data['lastName'],
        course: data['course'],
        term: data['term'],
        offices: List.from(data['offices']),
        goals: List.from(data['goals']),
        motto: data['motto'],
        faculty: data['faculty'],
        image: data['image'],
        isFavorite: data['isFavorite'] ?? false,
      );

  final int id;
  final String firstName;
  final String lastName;
  final String course;
  final int term;
  final List<String> offices;
  final List<String> goals;
  final String motto;
  final String faculty;
  final Image image;

  // changeable
  bool isFavorite = false;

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
