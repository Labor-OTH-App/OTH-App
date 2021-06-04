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
  final List<Candidate> candidates;
  final List<Candidate> favoriteCandidates;
  final String type;

  CandidateLoaded(this.candidates, this.favoriteCandidates, this.type);

  @override
  List<Object> get props => [candidates, this.favoriteCandidates, this.type];
}

class CandidateFailed extends CandidateState {}

