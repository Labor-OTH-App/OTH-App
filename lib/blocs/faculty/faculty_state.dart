import 'package:equatable/equatable.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/meta/professor.dart';
import 'package:oth_app/models/meta/semester.dart';
import 'package:oth_app/models/timetable/lecture.dart';

abstract class FacultyState extends Equatable {
  const FacultyState() : super();

  @override
  List<Object> get props => [];
}

class FacultyUninitialized extends FacultyState {}

class FacultyLoading extends FacultyState {}

class FacultyLoaded extends FacultyState {
  const FacultyLoaded(
    this.faculties,
    this.professors,
    this.semesters,
    this.lectures,
  );

  final List<Faculty> faculties;
  final List<Professor> professors;
  final List<Semester> semesters;
  final List<Lecture> lectures;

  @override
  List<Object> get props => [faculties, professors, semesters, lectures];
}

class FacultyLoadingError extends FacultyState {}
