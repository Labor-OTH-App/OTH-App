import 'package:equatable/equatable.dart';

abstract class ElectionEvent extends Equatable {
  const ElectionEvent();

  List<Object> get props => [];
}

class InitElection extends ElectionEvent {}

class UpdateElection extends ElectionEvent {}
