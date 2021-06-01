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

  CandidateBloc() {
    _electionRepository = ElectionRepository.instance;
    _electionFavoriteStore = ElectionFavoriteStore.instance;

    _candidates = [];
    _favoriteCandidates = [];
  }

  @override
  CandidateState get initialState => CandidateUninitialized(); // TODO

  @override
  Stream<CandidateState> mapEventToState(CandidateEvent event) async* {
    try {
      yield CandidateLoading();
      if (event is InitCandidate) {
        this._favoriteCandidates = List.empty();
        // await _loadFavoriteCandidates(); // TODO
        print("hi");

        // Loading the data from the backend
        var candidatesBackend = await _electionRepository.getCandidates();
        print("hi2");
        this._candidates =
            _markFavoriteCandidates(candidatesBackend, _favoriteCandidates);
        print("hi3");
      } else if (event is UpdateFavoriteStatus) {
        _updateFavouritesList(event.candidate);
      } else if (event is DeleteFavorites) {
        _deleteFavouritesList();
      }
      print("hi4");
      yield CandidateLoaded(this._candidates, this._favoriteCandidates);
      print("hi5");
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      yield CandidateFailed();
    }
  }

  Future<List<Candidate>> _loadFavoriteCandidates() async =>
      await _electionFavoriteStore.getAll();

  void _updateFavouritesList(Candidate candidate) {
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
    else
      this._favoriteCandidates.add(candidate);

    this._electionFavoriteStore.update(this._favoriteCandidates);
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
      List<Candidate> jobs, List<Candidate> favoriteJobs) {
    for (int i = 0; i < jobs.length; i++) {
      for (int k = 0; k < favoriteJobs.length; k++) {
        if (jobs[i].id == favoriteJobs[k].id) {
          jobs[i].isFavorite = favoriteJobs[k].isFavorite;
          continue;
        }
      }
    }
    return jobs;
  }
}
