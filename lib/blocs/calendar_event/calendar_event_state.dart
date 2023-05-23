import 'package:equatable/equatable.dart';
import 'package:oth_app/models/calendar/event_category.dart';

abstract class CalendarEventState extends Equatable {
  const CalendarEventState() : super();

  @override
  List<Object> get props => [];
}

class CalendarEventUninitialized extends CalendarEventState {}

class CalendarEventLoaded extends CalendarEventState {
  const CalendarEventLoaded(this.eventCategories);

  final List<EventCategory> eventCategories;

  @override
  List<Object> get props => [eventCategories];
}

class CalendarEventLoading extends CalendarEventState {}

class CalendarEventLoadingError extends CalendarEventState {}
