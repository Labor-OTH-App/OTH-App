import 'package:equatable/equatable.dart';
import 'package:oth_app/models/calendar/event.dart';

abstract class EventsState extends Equatable {
  const EventsState();

  @override
  List<Object> get props => [];
}

class EventsUninitialized extends EventsState {}

class EventsLoading extends EventsState {}

class EventsLoaded extends EventsState {
  final Map<DateTime, List<Event>> _eventsMappedToDays;
  final Map<DateTime, double> _scrollingOffsets;

  EventsLoaded(this._eventsMappedToDays, this._scrollingOffsets);

  Map<DateTime, List<Event>> get getEventsMappedToDays => _eventsMappedToDays;
  Map<DateTime, double> get getScrollingOffsets => _scrollingOffsets;

  @override
  List<Object> get props => [_eventsMappedToDays, _scrollingOffsets];
}

class NoInternetConnection extends EventsState {}

class EventsLoadingError extends EventsState {}