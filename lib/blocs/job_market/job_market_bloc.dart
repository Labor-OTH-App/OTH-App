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
  JobMarketRepository _jobMarketRepository;
  JobMarketFavoriteJobsStore _jobMarketFavoriteJobsStore;

  // In memory version of the data
  List<JobItem> _loadedJobItems;
  List<JobItem> _favouriteJobItems;

  JobMarketBloc() {
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketFavoriteJobsStore = JobMarketFavoriteJobsStore.instance;

    _loadedJobItems = [];
    _favouriteJobItems = [];
  }

  @override
  JobMarketState get initialState => JobMarketUninitialized();

  @override
  Stream<JobMarketState> mapEventToState(JobMarketEvent event) async* {
    try {
      yield JobMarketLoading();
      if (event is InitJobMarket) {
        // Loading the data stored on the device
        _favouriteJobItems = await _loadFavoriteJobItems();
        //this._selectedJobFilter = await _loadSelectedFilter();

        // Loading the data from the backend
        final backendJobItems = await _jobMarketRepository.getJobs();

        // Set the favourite state for all jobs being loaded from the backend and also being part of the favourites list
        _loadedJobItems =
            _markFavoriteJobs(backendJobItems, _favouriteJobItems);
      } else if (event is UpdateJobMarket) {
        // Loading the data from the backend using the search parameters set in the event
        final List<JobItem> jobItems = await _jobMarketRepository.getJobs(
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

        _loadedJobItems = _markFavoriteJobs(jobItems, _favouriteJobItems);
      } else if (event is UpdateFavouriteStatus) {
        await _updateFavouritesList(event.jobItem);
      } else if (event is DeleteFavourites) {
        await _deleteFavouritesList();
      }
      final DateTime lastDate = await JobMarketScreen.getLastVisitedDate();
      final int newItemCount = _calcNewItemCount(_loadedJobItems, lastDate);
      yield JobMarketLoaded(_loadedJobItems, _favouriteJobItems, newItemCount);
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading job market data.', error, stacktrace);
      yield JobMarketFailed();
    }
  }

  Future<List<JobItem>> _loadFavoriteJobItems() async =>
      await _jobMarketFavoriteJobsStore.getAll();

  Future<void> _updateFavouritesList(JobItem jobItem) async {
    final favouritesIndex =
        _favouriteJobItems.indexWhere((cJobItem) => cJobItem.id == jobItem.id);
    final normalIndex =
        _loadedJobItems.indexWhere((cJobItem) => cJobItem.id == jobItem.id);

    if (normalIndex != -1) {
      _loadedJobItems[normalIndex].isFavorite =
          !_loadedJobItems[normalIndex].isFavorite;
    }

    if (favouritesIndex != -1) {
      _favouriteJobItems.removeAt(favouritesIndex);
    } else {
      _favouriteJobItems.add(jobItem);
    }

    await _jobMarketFavoriteJobsStore.update(_favouriteJobItems);
  }

  Future<void> _deleteFavouritesList() async {
    // Set isFavourite = false for each favourite that is still part of the loadedJobItems
    for (final favourite in _favouriteJobItems) {
      final jobItemIndex =
          _loadedJobItems.indexWhere((jobItem) => jobItem.id == favourite.id);

      if (jobItemIndex != -1) {
        _loadedJobItems[jobItemIndex].isFavorite = false;
      }
    }

    _favouriteJobItems = [];
    await _jobMarketFavoriteJobsStore.deleteAll();
  }

  List<JobItem> _markFavoriteJobs(
      List<JobItem> jobs, List<JobItem> favoriteJobs) {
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
