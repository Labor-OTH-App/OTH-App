import 'package:equatable/equatable.dart';
import 'package:oth_app/models/faculty.dart';

abstract class FacultyState extends Equatable {
  FacultyState([List props = const []]) : super(props);
}

class FacultyUninitialized extends FacultyState {
  @override
  String toString() => 'FacultiesUninitialized';
}

class FacultiesLoaded extends FacultyState {
  final List<Faculty> faculties;

  FacultiesLoaded(this.faculties);

  @override
  String toString() =>
      'FacultiesLoaded { faculties: ${faculties.toString()} } ';
}

class FacultiesLoading extends FacultyState {
  @override
  String toString() => 'FacultiesLoading';
}

class FacultiesFailed extends FacultyState {
  @override
  String toString() => 'FacultiesFailed';
}
