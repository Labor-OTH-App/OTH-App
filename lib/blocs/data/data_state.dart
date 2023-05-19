import 'package:equatable/equatable.dart';
import 'package:oth_app/models/calendar/event_category.dart';

abstract class DataState extends Equatable {
  const DataState() : super();

  @override
  List<Object> get props => [];
}

class DataUninitialized extends DataState {}

class DataLoaded extends DataState {
  const DataLoaded(this.eventCategories);

  final List<EventCategory> eventCategories;

  @override
  List<Object> get props => [eventCategories];
}

class DataLoading extends DataState {}

class DataLoadingError extends DataState {}
