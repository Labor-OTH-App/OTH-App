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

  const CalendarLoaded(this._events, this._filters);
  final List<Event> _events;
  final List<String> _filters;

  List<Event> get events => _events;

  List<String> get filters => _filters;

  @override
  List<Object> get props => [_events, _filters];
}

class CalendarLoadingError extends CalendarState {}
