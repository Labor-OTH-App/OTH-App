import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/data/election_favorite_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/repositories/election_repository.dart';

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

    _type = 'Senat';
  }

  @override
  CandidateState get initialState => CandidateUninitialized();

  @override
  Stream<CandidateState> mapEventToState(CandidateEvent event) async* {
    try {
      yield CandidateLoading();
      if (event is InitCandidate) {
        _favoriteCandidates = await _loadFavoriteCandidates();

        // Loading the data from the backend
        final candidatesBackend = await _electionRepository.getCandidates();
        _candidates =
            _markFavoriteCandidates(candidatesBackend, _favoriteCandidates);
      } else if (event is UpdateFavoriteStatus) {
        await _updateFavoritesList(event.candidate);
      } else if (event is DeleteFavorites) {
        await _deleteFavouritesList();
      } else if (event is UpdateFilterType) {
        _updateFiltertype(event.type);
      }
      // this._candidates = filterCandidatesForType(this._candidates, this._type);
      yield CandidateLoaded(_candidates, _favoriteCandidates, _type);
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading candidates.', error, stacktrace);
      yield CandidateFailed();
    }
  }

  Future<List<Candidate>> _loadFavoriteCandidates() async =>
      await _electionFavoriteStore.getAll();

  Future<void> _updateFavoritesList(Candidate candidate) async {
    final favoritesIndex = _favoriteCandidates
        .indexWhere((itCandidate) => itCandidate.id == candidate.id);
    final normalIndex =
        _candidates.indexWhere((itCandidate) => itCandidate.id == candidate.id);

    if (normalIndex != -1) {
      _candidates[normalIndex].isFavorite =
          !_candidates[normalIndex].isFavorite;
    }

    if (favoritesIndex != -1) {
      _favoriteCandidates.removeAt(favoritesIndex);
    } else {
      candidate.isFavorite = true;
      _favoriteCandidates.add(candidate);
    }

    await _electionFavoriteStore.update(_favoriteCandidates);
  }

  void _updateFiltertype(String type) {
    _type = type;
  }

  Future<void> _deleteFavouritesList() async {
    for (final favorite in _favoriteCandidates) {
      final candidateIndex =
          _candidates.indexWhere((candidate) => candidate.id == favorite.id);

      if (candidateIndex != -1) {
        _candidates[candidateIndex].isFavorite = false;
      }
    }

    _favoriteCandidates = [];
    await _electionFavoriteStore.deleteAll();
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
