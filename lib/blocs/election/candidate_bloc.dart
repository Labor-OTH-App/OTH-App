import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/data/election_favorite_store.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/repositories/election_repository.dart';

import 'candidate_state.dart';

class CandidateBloc extends Bloc<CandidateEvent, CandidateState> {
  ElectionRepository _electionRepository;
  ElectionFavoriteStore _electionFavoriteStore;

  List<Candidate> _candidates;
  List<Candidate> _favoriteCandidates;

  String _type;

  CandidateBloc() {
    _electionRepository = ElectionRepository.instance;
    _electionFavoriteStore = ElectionFavoriteStore.instance;

    _candidates = [];
    _favoriteCandidates = [];

    _type = "Senat";
  }

  @override
  CandidateState get initialState => CandidateUninitialized();

  @override
  Stream<CandidateState> mapEventToState(CandidateEvent event) async* {
    try {
      yield CandidateLoading();
      if (event is InitCandidate) {
        this._favoriteCandidates = await _loadFavoriteCandidates();

        // Loading the data from the backend
        var candidatesBackend = await _electionRepository.getCandidates();
        this._candidates =
            _markFavoriteCandidates(candidatesBackend, _favoriteCandidates);
      } else if (event is UpdateFavoriteStatus) {
        _updateFavoritesList(event.candidate);
      } else if (event is DeleteFavorites) {
        _deleteFavouritesList();
      } else if (event is UpdateFilterType) {
        _updateFiltertype(event.type);
      }
      // this._candidates = filterCandidatesForType(this._candidates, this._type);
      yield CandidateLoaded(
          this._candidates, this._favoriteCandidates, this._type);
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      yield CandidateFailed();
    }
  }

  Future<List<Candidate>> _loadFavoriteCandidates() async =>
      await _electionFavoriteStore.getAll();

  void _updateFavoritesList(Candidate candidate) {
    var favoritesIndex = this
        ._favoriteCandidates
        .indexWhere((itCandidate) => itCandidate.id == candidate.id);
    var normalIndex = this
        ._candidates
        .indexWhere((itCandidate) => itCandidate.id == candidate.id);

    if (normalIndex != -1)
      this._candidates[normalIndex].isFavorite =
          !this._candidates[normalIndex].isFavorite;

    if (favoritesIndex != -1)
      this._favoriteCandidates.removeAt(favoritesIndex);
    else {
      candidate.isFavorite = true;
      this._favoriteCandidates.add(candidate);
    }

    this._electionFavoriteStore.update(this._favoriteCandidates);
  }

  void _updateFiltertype(String type) {
    _type = type;
  }

  void _deleteFavouritesList() {
    this._favoriteCandidates.forEach((favorite) {
      var candidateIndex = this
          ._candidates
          .indexWhere((candidate) => candidate.id == favorite.id);

      if (candidateIndex != -1)
        this._candidates[candidateIndex].isFavorite = false;
    });

    this._favoriteCandidates = [];
    this._electionFavoriteStore.deleteAll();
  }

  List<Candidate> _markFavoriteCandidates(
      List<Candidate> candidates, List<Candidate> favoriteJobs) {
    for (int i = 0; i < candidates.length; i++) {
      for (int k = 0; k < favoriteJobs.length; k++) {
        if (candidates[i].id == favoriteJobs[k].id) {
          candidates[i].isFavorite = favoriteJobs[k].isFavorite;
          continue;
        }
      }
    }
    return candidates;
  }
}
