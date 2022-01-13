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
  final List<Subject> _subjects;

  const TimetableLoaded(this._subjects);

  List<Subject> get subjects => _subjects;

  @override
  List<Object> get props => [_subjects];
}

class TimetableLoadingError extends TimetableState {}
