import 'package:equatable/equatable.dart';
import 'package:oth_app/models/timetable/lecture.dart';

abstract class LectureState extends Equatable {
  const LectureState() : super();

  @override
  List<Object> get props => [];
}

class LectureUninitialized extends LectureState {}

class LectureLoading extends LectureState {}

class LectureLoaded extends LectureState {
  const LectureLoaded(this.lectures);

  final List<Lecture> lectures;

  @override
  List<Object> get props => [lectures];
}

class LectureLoadingError extends LectureState {}
