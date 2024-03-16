import 'package:equatable/equatable.dart';

abstract class FeedSelectorEvent extends Equatable {
  const FeedSelectorEvent();

  @override
  List<Object> get props => [];
}

class InitFeedSelector extends FeedSelectorEvent {}
