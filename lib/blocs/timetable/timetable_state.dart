import 'package:equatable/equatable.dart';
import 'package:oth_app/models/timetable/subject.dart';

abstract class TimetableState extends Equatable {
  const TimetableState();

  @override
  List<Object> get props => [];
}

class TimetableUninitialized extends TimetableState {}

class TimetableLoading extends TimetableState {}

class TimetableLoaded extends TimetableState {
  const TimetableLoaded(this.subjects);

  final List<Subject> subjects;

  @override
  List<Object> get props => [subjects];
}

class TimetableLoadingError extends TimetableState {}
