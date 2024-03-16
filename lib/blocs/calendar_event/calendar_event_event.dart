import 'package:equatable/equatable.dart';

abstract class CalendarEventEvent extends Equatable {
  const CalendarEventEvent();

  @override
  List<Object> get props => [];
}

class InitCalendarEvent extends CalendarEventEvent {}

class UpdateCalendarEvent extends CalendarEventEvent {}
