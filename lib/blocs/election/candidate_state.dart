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

  CandidateLoaded(this.candidates, this.favoriteCandidates);

  @override
  List<Object> get props => [candidates]; // TODO favorite? oder brauch ich das überhaupt?
}

class CandidateFailed extends CandidateState {}

