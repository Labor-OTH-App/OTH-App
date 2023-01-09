import 'package:equatable/equatable.dart';
import 'package:oth_app/models/timetable/lecture.dart';

abstract class LectureState extends Equatable {
  const LectureState([List props = const []]) : super(props);
}

class LectureUninitialized extends LectureState {
  @override
  String toString() => 'LectureUninitialized';
}

class LectureLoaded extends LectureState {
  final List<Lecture> lectures;

  const LectureLoaded(this.lectures);

  @override
  String toString() => 'LectureLoaded { Lectures: ${lectures.toString()}} ';
}

class LectureLoading extends LectureState {
  @override
  String toString() => 'LectureLoading';
}

class LectureFailed extends LectureState {
  @override
  String toString() => 'LectureFailed';
}
