import 'package:equatable/equatable.dart';
import 'package:oth_app/models/calendar/event.dart';

abstract class CalendarState extends Equatable {
  const CalendarState();

  @override
  List<Object> get props => [];
}

class CalendarUninitialized extends CalendarState {}

class CalendarLoading extends CalendarState {}

class CalendarLoaded extends CalendarState {
  const CalendarLoaded(this.events, this.filters);

  final List<Event> events;
  final List<String> filters;

  @override
  List<Object> get props => [events, filters];
}

class CalendarLoadingError extends CalendarState {}
