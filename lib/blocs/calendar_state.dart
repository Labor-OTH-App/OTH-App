import 'package:equatable/equatable.dart';
import 'package:oth_app/models/event.dart';

abstract class CalendarState extends Equatable {
  const CalendarState();

  @override
  List<Object> get props => [];
}

class CalendarUninitialized extends CalendarState {}

class CalendarEventsLoading extends CalendarState {}

class CalendarEventsLoaded extends CalendarState {
  final Map<DateTime, List<Event>> _eventsMappedToDays;
  final Map<DateTime, double> _scrollingOffsets;

  CalendarEventsLoaded(this._eventsMappedToDays, this._scrollingOffsets);

  Map<DateTime, List<Event>> get getEventsMappedToDays => _eventsMappedToDays;
  Map<DateTime, double> get getScrollingOffsets => _scrollingOffsets;

  @override
  List<Object> get props => [_eventsMappedToDays, _scrollingOffsets];
}

class NoInternetConnection extends CalendarState {}

class CalendarEventsLoadingError extends CalendarState {}