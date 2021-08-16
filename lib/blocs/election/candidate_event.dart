import 'package:equatable/equatable.dart';
import 'package:oth_app/models/election/candidate.dart';

abstract class CandidateEvent extends Equatable {
  const CandidateEvent();

  @override
  List<Object> get props => [];
}

class InitCandidate extends CandidateEvent {}

class UpdateFavoriteStatus extends CandidateEvent {
  final Candidate candidate;

  UpdateFavoriteStatus(this.candidate);
}

class UpdateFilterType extends CandidateEvent {
  final String type;

  UpdateFilterType(this.type);
}

class DeleteFavorites extends CandidateEvent {}
