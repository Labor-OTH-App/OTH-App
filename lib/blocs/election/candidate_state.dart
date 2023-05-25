import 'package:equatable/equatable.dart';
import 'package:oth_app/models/election/candidate.dart';

abstract class CandidateState extends Equatable {
  const CandidateState();

  @override
  List<Object> get props => [];
}

class CandidateUninitialized extends CandidateState {}

class CandidateLoading extends CandidateState {}

class CandidateLoaded extends CandidateState {
  const CandidateLoaded(this.candidates, this.favoriteCandidates, this.type);

  final List<Candidate> candidates;
  final List<Candidate> favoriteCandidates;
  final String type;

  @override
  List<Object> get props => [candidates, favoriteCandidates, type];
}

class CandidateLoadingError extends CandidateState {}
