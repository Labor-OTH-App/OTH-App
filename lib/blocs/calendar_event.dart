import 'package:equatable/equatable.dart';

abstract class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object> get props => [];
}

class LoadEvents extends CalendarEvent {
  final DateTime currentMonth;

  LoadEvents(this.currentMonth);

  @override
  List<Object> get props => [currentMonth];
}

class LoadEventsOnlyOffline extends CalendarEvent {
  final DateTime startTime;

  LoadEventsOnlyOffline(this.startTime);

  @override
  List<Object> get props => [startTime];
}

class FilterEvents extends CalendarEvent {}

class SearchEvents extends CalendarEvent {
  final String searchTerm;

  SearchEvents(this.searchTerm);

  @override
  List<Object> get props => [searchTerm];
}
