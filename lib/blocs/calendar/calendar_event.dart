import 'package:equatable/equatable.dart';

abstract class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object> get props => [];
}

class ChangeMonth extends CalendarEvent {
}

class SetScrollingOffsets extends CalendarEvent {
  final Map<DateTime, double> scrollingOffsets;

  SetScrollingOffsets(this.scrollingOffsets);

  @override
  List<Object> get props => [scrollingOffsets];

}