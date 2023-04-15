import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/data/election_favorite_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/repositories/election_repository.dart';

class CandidateBloc extends Bloc<CandidateEvent, CandidateState> {
  CandidateBloc() : super(CandidateUninitialized()) {
    _electionRepository = ElectionRepository.instance;
    _electionFavoriteStore = ElectionFavoriteStore.instance;

    _candidates = [];
    _favoriteCandidates = [];

    _type = 'Senat';

    on<CandidateEvent>(_mapCandidateEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitCandidate>(_mapInitCandidateToState);
    on<UpdateFavoriteStatus>(_mapUpdateFavoriteStatusToState);
    on<DeleteFavorites>(_mapDeleteFavoritesToState);
    on<UpdateFilterType>(_mapUpdateFilterTypeToState);
    */
  }

  ElectionRepository _electionRepository;
  ElectionFavoriteStore _electionFavoriteStore;
  List<Candidate> _candidates;
  List<Candidate> _favoriteCandidates;
  String _type;

  Future<void> _mapCandidateEventToState(
    CandidateEvent event,
    Emitter<CandidateState> emit,
  ) async {
    try {
      emit(CandidateLoading());
      if (event is InitCandidate) {
        _favoriteCandidates = await _loadFavoriteCandidates();

        // Loading the data from the backend
        final candidatesBackend = await _electionRepository.getCandidates();
        _candidates =
            _markFavoriteCandidates(candidatesBackend, _favoriteCandidates);
      } else if (event is UpdateFavoriteStatus) {
        _updateFavoritesList(event.candidate);
      } else if (event is DeleteFavorites) {
        _deleteFavoritesList();
      } else if (event is UpdateFilterType) {
        _type = event.type;
      }
      emit(CandidateLoaded(_candidates, _favoriteCandidates, _type));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading candidates.', error, stacktrace);
      emit(CandidateLoadingError());
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitCandidateToState(
    InitCandidate event,
    Emitter<CandidateState> emit,
  ) async {
    emit(CandidateLoading());
    try {
      _favoriteCandidates = await _loadFavoriteCandidates();

      // Loading the data from the backend
      final candidatesBackend = await _electionRepository.getCandidates();
      _candidates =
          _markFavoriteCandidates(candidatesBackend, _favoriteCandidates);

      emit(CandidateLoaded(_candidates, _favoriteCandidates, _type));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading candidates.', error, stacktrace);
      emit(CandidateLoadingError());
    }
  }

  Future<void> _mapUpdateFavoriteStatusToState(
    UpdateFavoriteStatus event,
    Emitter<CandidateState> emit,
  ) async {
    emit(CandidateLoading());
    try {
      _updateFavoritesList(event.candidate);

      emit(CandidateLoaded(_candidates, _favoriteCandidates, _type));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while updating candidate favorites.',
        error,
        stacktrace,
      );
      emit(CandidateLoadingError());
    }
  }

  Future<void> _mapDeleteFavoritesToState(
    DeleteFavorites event,
    Emitter<CandidateState> emit,
  ) async {
    emit(CandidateLoading());
    try {
      _deleteFavoritesList();

      emit(CandidateLoaded(_candidates, _favoriteCandidates, _type));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while deleting candidate favorites.',
        error,
        stacktrace,
      );
      emit(CandidateLoadingError());
    }
  }

  Future<void> _mapUpdateFilterTypeToState(
    UpdateFilterType event,
    Emitter<CandidateState> emit,
  ) async {
    emit(CandidateLoading());
    try {
      _type = event.type;

      emit(CandidateLoaded(_candidates, _favoriteCandidates, _type));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while updating candidate filter type.',
        error,
        stacktrace,
      );
      emit(CandidateLoadingError());
    }
  }
  */

  Future<List<Candidate>> _loadFavoriteCandidates() async =>
      _electionFavoriteStore.getAll();

  void _updateFavoritesList(Candidate candidate) {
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

    unawaited(_electionFavoriteStore.update(_favoriteCandidates));
  }

  void _deleteFavoritesList() {
    for (final favorite in _favoriteCandidates) {
      final candidateIndex =
          _candidates.indexWhere((candidate) => candidate.id == favorite.id);

      if (candidateIndex != -1) {
        _candidates[candidateIndex].isFavorite = false;
      }
    }

    _favoriteCandidates.clear();
    unawaited(_electionFavoriteStore.deleteAll());
  }

  List<Candidate> _markFavoriteCandidates(
    List<Candidate> candidates,
    List<Candidate> favoriteJobs,
  ) {
    for (var i = 0; i < candidates.length; i++) {
      for (var k = 0; k < favoriteJobs.length; k++) {
        if (candidates[i].id == favoriteJobs[k].id) {
          candidates[i].isFavorite = favoriteJobs[k].isFavorite;
          continue;
        }
      }
    }
    return candidates;
  }
}
