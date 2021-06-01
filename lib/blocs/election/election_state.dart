import 'package:equatable/equatable.dart';
import 'package:oth_app/models/election/election_info.dart';

abstract class ElectionState extends Equatable {
  const ElectionState();

  List<Object> get props => [];
}

class ElectionUninitialized extends ElectionState {}

class ElectionLoading extends ElectionState {}

class ElectionLoaded extends ElectionState {

  final ElectionInfo info;

  ElectionLoaded(this.info);

  @override
  List<Object> get props => [info];
}

class ElectionLoadingError extends ElectionState {}