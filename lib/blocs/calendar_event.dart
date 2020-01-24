import 'package:equatable/equatable.dart';

abstract class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object> get props => [];
}

class LoadEvents extends CalendarEvent {
  final DateTime startTime;
  final DateTime endTime;

  LoadEvents(this.startTime, this.endTime);

  @override
  List<Object> get props => [startTime, endTime];
}

class LoadEventsOnlyOffline extends CalendarEvent {
  final DateTime startTime;

  LoadEventsOnlyOffline(this.startTime);

  @override
  List<Object> get props => [startTime];
}

class FilterEvents extends CalendarEvent {}
