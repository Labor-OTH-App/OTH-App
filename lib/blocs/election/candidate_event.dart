import 'package:equatable/equatable.dart';
import 'package:oth_app/models/election/candidate.dart';

abstract class CandidateEvent extends Equatable {
  const CandidateEvent();

  @override
  List<Object> get props => [];
}

class InitCandidate extends CandidateEvent {}

class UpdateFavoriteStatus extends CandidateEvent {
  const UpdateFavoriteStatus(this.candidate);

  final Candidate candidate;

  @override
  List<Object> get props => [candidate];
}

class UpdateFilterType extends CandidateEvent {
  const UpdateFilterType(this.type);

  final String type;

  @override
  List<Object> get props => [type];
}

class DeleteFavorites extends CandidateEvent {}
