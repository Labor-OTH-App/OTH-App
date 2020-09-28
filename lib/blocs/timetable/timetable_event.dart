import 'package:equatable/equatable.dart';

abstract class TimetableEvent extends Equatable {
  const TimetableEvent();

  @override
  List<Object> get props => [];
}

class InitTimetable extends TimetableEvent {}

class UpdateTimetable extends TimetableEvent {}

class MockTimetableData extends TimetableEvent {}