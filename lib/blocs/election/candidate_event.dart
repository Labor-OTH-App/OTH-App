import 'package:equatable/equatable.dart';
import 'package:oth_app/models/election/candidate.dart';

abstract class CandidateEvent extends Equatable {
  const CandidateEvent();

  @override
  List<Object> get props => [];
}

class InitCandidate extends CandidateEvent {}

class UpdateFavoriteStatus extends CandidateEvent {
  const UpdateFavoriteStatus(this._candidate);

  final Candidate _candidate;

  Candidate get candidate => _candidate;
}

class UpdateFilterType extends CandidateEvent {
  const UpdateFilterType(this._type);

  final String _type;

  String get type => _type;
}

class DeleteFavorites extends CandidateEvent {}
