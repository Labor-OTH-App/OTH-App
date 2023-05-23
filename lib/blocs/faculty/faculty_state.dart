import 'package:equatable/equatable.dart';
import 'package:oth_app/models/timetable/lecture.dart';

abstract class FacultyState extends Equatable {
  const FacultyState() : super();

  @override
  List<Object> get props => [];
}

class FacultyUninitialized extends FacultyState {}

class FacultyLoading extends FacultyState {}

class FacultyLoaded extends FacultyState {
  const FacultyLoaded(this.lectures);

  final List<Lecture> lectures;

  @override
  List<Object> get props => [lectures];
}

class FacultyLoadingError extends FacultyState {}
