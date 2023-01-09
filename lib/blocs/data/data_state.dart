import 'package:equatable/equatable.dart';
import 'package:oth_app/models/calendar/event_category.dart';

abstract class DataState extends Equatable {
  const DataState([List props = const []]) : super(props);
}

class DataUninitialized extends DataState {
  @override
  String toString() => 'DataUninitialized';
}

class DataLoaded extends DataState {

  const DataLoaded(this.eventCategories);
  final List<EventCategory> eventCategories;

  @override
  String toString() => 'DataLoaded { Data: ${eventCategories.toString()}} ';
}

class DataLoading extends DataState {
  @override
  String toString() => 'DataLoading';
}

class DataFailed extends DataState {
  @override
  String toString() => 'DataFailed';
}
