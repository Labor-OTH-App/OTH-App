import 'package:equatable/equatable.dart';
import 'package:oth_app/models/election/election_info.dart';

abstract class ElectionState extends Equatable {
  const ElectionState();

  @override
  List<Object> get props => [];
}

class ElectionUninitialized extends ElectionState {}

class ElectionLoading extends ElectionState {}

class ElectionLoaded extends ElectionState {
  const ElectionLoaded(this._info);

  final ElectionInfo _info;

  ElectionInfo get info => _info;
}

class ElectionLoadingError extends ElectionState {}
