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
  const CandidateLoaded(this._candidates, this._favoriteCandidates, this._type);

  final List<Candidate> _candidates;
  final List<Candidate> _favoriteCandidates;
  final String _type;

  List<Candidate> get candidates => _candidates;
  List<Candidate> get favoriteCandidates => _favoriteCandidates;
  String get type => _type;
}

class CandidateLoadingError extends CandidateState {}
