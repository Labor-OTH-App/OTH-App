import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/data/job_market/job_market_favorite_jobs_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:oth_app/screens/job_market/job_market_screen.dart';

class JobMarketBloc extends Bloc<JobMarketEvent, JobMarketState> {
  JobMarketBloc() : super(JobMarketUninitialized()) {
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketFavoriteJobsStore = JobMarketFavoriteJobsStore.instance;

    _loadedJobItems = [];
    _favoriteJobItems = [];

    on<JobMarketEvent>(_mapJobMarketEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitJobMarket>(_mapInitJobMarketToState);
    on<UpdateJobMarket>(_mapUpdateJobMarketToState);
    on<UpdateFavoriteStatus>(_mapUpdateFavoriteStatusToState);
    on<DeleteFavorites>(_mapDeleteFavoritesToState);
    */
  }

  JobMarketRepository _jobMarketRepository;
  JobMarketFavoriteJobsStore _jobMarketFavoriteJobsStore;

  // In memory version of the data
  List<JobItem> _loadedJobItems;
  List<JobItem> _favoriteJobItems;

  Future<void> _mapJobMarketEventToState(
    JobMarketEvent event,
    Emitter<JobMarketState> emit,
  ) async {
    try {
      emit(JobMarketLoading());
      if (event is InitJobMarket) {
        // Loading the data stored on the device
        _favoriteJobItems = await _loadFavoriteJobItems();

        // Loading the data from the backend
        final backendJobItems = await _jobMarketRepository.getJobs();

        // Set the favourite state for all jobs being loaded from the backend
        // and also being part of the favourites list
        _loadedJobItems = _markFavoriteJobs(backendJobItems, _favoriteJobItems);
      } else if (event is UpdateJobMarket) {
        // Loading the data from the backend using the search parameters set
        // in the event
        final jobItems = await _jobMarketRepository.getJobs(
          faculty: event.faculty,
          type: event.type,
          industry: event.industries,
          text: event.jobTitle,
          country: event.country,
          company: event.company,
          location: event.location,
          since: event.since,
          max: event.max,
        );

        _loadedJobItems = _markFavoriteJobs(jobItems, _favoriteJobItems);
      } else if (event is UpdateFavoriteStatus) {
        _updateFavoritesList(event.jobItem);
      } else if (event is DeleteFavorites) {
        _deleteFavoritesList();
      }
      final lastDate = await JobMarketScreen.getLastVisitedDate();
      final newItemCount = _calcNewItemCount(_loadedJobItems, lastDate);
      emit(JobMarketLoaded(_loadedJobItems, _favoriteJobItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading job market data.', error, stacktrace);
      emit(JobMarketLoadingError());
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitJobMarketToState(
    InitJobMarket event,
    Emitter<JobMarketState> emit,
  ) async {
    emit(JobMarketLoading());
    try {
      // Loading the data stored on the device
      _favoriteJobItems = await _loadFavoriteJobItems();

      // Loading the data from the backend
      final backendJobItems = await _jobMarketRepository.getJobs();

      // Set the favourite state for all jobs being loaded from the backend
      // and also being part of the favourites list
      _loadedJobItems = _markFavoriteJobs(backendJobItems, _favoriteJobItems);

      // Load the number of new jobs
      final lastDate = await JobMarketScreen.getLastVisitedDate();
      final newItemCount = _calcNewItemCount(_loadedJobItems, lastDate);

      emit(JobMarketLoaded(_loadedJobItems, _favoriteJobItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading job market data.', error, stacktrace);
      emit(JobMarketLoadingError());
    }
  }

  Future<void> _mapUpdateJobMarketToState(
    UpdateJobMarket event,
    Emitter<JobMarketState> emit,
  ) async {
    emit(JobMarketLoading());
    try {
      // Loading the data from the backend using the search parameters set
      // in the event
      final jobItems = await _jobMarketRepository.getJobs(
        faculty: event.faculty,
        type: event.type,
        industry: event.industries,
        text: event.jobTitle,
        country: event.country,
        company: event.company,
        location: event.location,
        since: event.since,
        max: event.max,
      );

      _loadedJobItems = _markFavoriteJobs(jobItems, _favoriteJobItems);

      // Load the number of new jobs
      final lastDate = await JobMarketScreen.getLastVisitedDate();
      final newItemCount = _calcNewItemCount(_loadedJobItems, lastDate);

      emit(JobMarketLoaded(_loadedJobItems, _favoriteJobItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading job market data.', error, stacktrace);
      emit(JobMarketLoadingError());
    }
  }

  Future<void> _mapUpdateFavoriteStatusToState(
    UpdateFavoriteStatus event,
    Emitter<JobMarketState> emit,
  ) async {
    emit(JobMarketLoading());
    try {
      _updateFavoritesList(event.jobItem);

      // Load the number of new jobs
      final lastDate = await JobMarketScreen.getLastVisitedDate();
      final newItemCount = _calcNewItemCount(_loadedJobItems, lastDate);

      emit(JobMarketLoaded(_loadedJobItems, _favoriteJobItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading job market data.', error, stacktrace);
      emit(JobMarketLoadingError());
    }
  }

  Future<void> _mapDeleteFavoritesToState(
    DeleteFavorites event,
    Emitter<JobMarketState> emit,
  ) async {
    emit(JobMarketLoading());
    try {
      _deleteFavoritesList();

      // Load the number of new jobs
      final lastDate = await JobMarketScreen.getLastVisitedDate();
      final newItemCount = _calcNewItemCount(_loadedJobItems, lastDate);

      emit(JobMarketLoaded(_loadedJobItems, _favoriteJobItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading job market data.', error, stacktrace);
      emit(JobMarketLoadingError());
    }
  }
  */

  Future<List<JobItem>> _loadFavoriteJobItems() async =>
      _jobMarketFavoriteJobsStore.getAll();

  void _updateFavoritesList(JobItem jobItem) {
    final favoritesIndex =
        _favoriteJobItems.indexWhere((cJobItem) => cJobItem.id == jobItem.id);
    final normalIndex =
        _loadedJobItems.indexWhere((cJobItem) => cJobItem.id == jobItem.id);

    if (normalIndex != -1) {
      _loadedJobItems[normalIndex].isFavorite =
          !_loadedJobItems[normalIndex].isFavorite;
    }

    if (favoritesIndex != -1) {
      _favoriteJobItems.removeAt(favoritesIndex);
    } else {
      _favoriteJobItems.add(jobItem);
    }

    unawaited(_jobMarketFavoriteJobsStore.update(_favoriteJobItems));
  }

  void _deleteFavoritesList() {
    // Set isFavorite = false for each favorite that is still part
    // of the loadedJobItems
    for (final favorite in _favoriteJobItems) {
      final jobItemIndex =
          _loadedJobItems.indexWhere((jobItem) => jobItem.id == favorite.id);

      if (jobItemIndex != -1) {
        _loadedJobItems[jobItemIndex].isFavorite = false;
      }
    }

    _favoriteJobItems = [];
    unawaited(_jobMarketFavoriteJobsStore.deleteAll());
  }

  List<JobItem> _markFavoriteJobs(
    List<JobItem> jobs,
    List<JobItem> favoriteJobs,
  ) {
    for (var i = 0; i < jobs.length; i++) {
      for (var k = 0; k < favoriteJobs.length; k++) {
        if (jobs[i].id == favoriteJobs[k].id) {
          jobs[i].isFavorite = favoriteJobs[k].isFavorite;
          continue;
        }
      }
    }
    return jobs;
  }

  int _calcNewItemCount(List<JobItem> jobItems, DateTime lastDate) {
    // set new item count
    var newItemCount = 0;
    for (final item in jobItems) {
      if (item.refreshDate.isAfter(lastDate)) {
        newItemCount++;
      }
    }
    return newItemCount;
  }
}
