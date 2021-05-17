import 'package:equatable/equatable.dart';

abstract class ElectionState extends Equatable {
  const ElectionState();

  List<Object> get props => [];
}

class ElectionUninitialized extends ElectionState {}

class ElectionLoading extends ElectionState {}

class ElectionLoaded extends ElectionState {

  final List electionTypes;

  ElectionLoaded(this.electionTypes);

  List<Object> get props => [electionTypes];
}

class ElectionLoadingError extends ElectionState {}