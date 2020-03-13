import 'package:equatable/equatable.dart';

abstract class EventsEvent extends Equatable {
  const EventsEvent();

  @override
  List<Object> get props => [];
}

class LoadAllEvents extends EventsEvent {
  final DateTime currentMonth;

  LoadAllEvents(this.currentMonth);

  @override
  List<Object> get props => [currentMonth];
}

class LoadEventsOfMonth extends EventsEvent {
  final DateTime currentMonth;

  LoadEventsOfMonth(this.currentMonth);

  @override
  List<Object> get props => [currentMonth];
}

class LoadEventsOnlyOffline extends EventsEvent {
  final DateTime startTime;

  LoadEventsOnlyOffline(this.startTime);

  @override
  List<Object> get props => [startTime];
}

class FilterEvents extends EventsEvent {}

class SearchEvents extends EventsEvent {
  final String searchTerm;

  SearchEvents(this.searchTerm);

  @override
  List<Object> get props => [searchTerm];
}
