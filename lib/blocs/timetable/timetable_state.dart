import 'package:equatable/equatable.dart';
import 'package:oth_app/models/meta/meta_data.dart';
import 'package:oth_app/models/timetable/subject.dart';

abstract class TimetableState extends Equatable {
  const TimetableState();

  @override
  List<Object> get props => [];
}

class TimetableUninitialized extends TimetableState {}

class TimetableLoading extends TimetableState {}

class TimetableLoaded extends TimetableState {
  const TimetableLoaded(this.subjects, this.metaData);

  final List<Subject> subjects;
  final MetaData metaData;

  @override
  List<Object> get props => [subjects];
}

class TimetableLoadingError extends TimetableState {}
