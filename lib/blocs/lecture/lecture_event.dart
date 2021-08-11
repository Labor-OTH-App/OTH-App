import 'package:equatable/equatable.dart';

abstract class LectureEvent extends Equatable {
  const LectureEvent();

  @override
  List<Object> get props => [];
}

class InitLecture extends LectureEvent {}

class UpdateLecture extends LectureEvent {}
