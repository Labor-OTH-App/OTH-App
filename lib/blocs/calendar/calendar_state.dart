import 'package:equatable/equatable.dart';

abstract class CalendarState extends Equatable {
  const CalendarState();

  @override
  List<Object> get props => [];
}

class CalendarUninitialized extends CalendarState {}

class CalendarOffsetsLoading extends CalendarState {}

class CalendarOffsetsLoaded extends CalendarState {
  final Map<DateTime, double> _scrollingOffsets;

  CalendarOffsetsLoaded(this._scrollingOffsets);

  Map<DateTime, double> get getScrollingOffsets => _scrollingOffsets;

  @override
  List<Object> get props => [_scrollingOffsets];
}