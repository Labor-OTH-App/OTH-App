import 'package:equatable/equatable.dart';
import 'package:oth_app/models/event.dart';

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

class EventsSearching extends EventsState {}

class EventsSeachResults extends EventsState {
  final List<Event> _results;

  EventsSeachResults(this._results);

  List<Event> get getResults => _results;

  @override
  List<Object> get props => [_results];
}

class NoInternetConnection extends EventsState {}

class EventsLoadingError extends EventsState {}