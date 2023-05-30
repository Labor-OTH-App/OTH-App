import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/job_market/job_market_favorite_jobs_store.dart';
import 'package:oth_app/data/job_market/job_market_selected_filter_store.dart';
import 'package:oth_app/helpers/job_market/job_market_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:oth_app/screens/job_market/job_market_screen.dart';

class JobMarketBloc extends Bloc<JobMarketEvent, JobMarketState> {
  JobMarketBloc() : super(JobMarketUninitialized()) {
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketFavoriteJobsStore = JobMarketFavoriteJobsStore.instance;
    _jobMarketSelectedFilterStore = JobMarketSelectedFilterStore.instance;

    _loadedJobItems = [];
    _favoriteJobItems = [];

    on<JobMarketEvent>(_mapJobMarketEventToState);
  }

  JobMarketRepository _jobMarketRepository;
  JobMarketFavoriteJobsStore _jobMarketFavoriteJobsStore;
  JobMarketSelectedFilterStore _jobMarketSelectedFilterStore;

  JobFilterOptions _jobFilterOptions;

  // In memory version of the data
  JobFilter _selectedJobFilter = JobFilter(
    jobTitle: '',
    jobTypes: <JobType>[],
    country: '',
    industries: <JobIndustry>[],
  );
  List<JobItem> _loadedJobItems;
  List<JobItem> _favoriteJobItems;

  Future<void> _mapJobMarketEventToState(
    JobMarketEvent event,
    Emitter<JobMarketState> emit,
  ) async {
    try {
      emit(JobMarketLoading());
      final lastDate = await JobMarketScreen.getLastVisitedDate();
      final newItemCount = _calcNewItemCount(_loadedJobItems, lastDate);

      // Load the job filter options
      _jobFilterOptions = await _jobMarketRepository.getJobMarketInformation()
        ..faculties = await FacultyStore.instance.getAll();
      if (event is InitJobMarket) {
        // Load the selected filter
        _selectedJobFilter = await _loadSelectedFilter();

        // Load the data stored on the device
        _favoriteJobItems = await _loadFavoriteJobItems();

        // Load the data from the backend
        final backendJobItems = await _jobMarketRepository.getJobs(
          faculty: _selectedJobFilter.faculty == null
              ? ''
              : _selectedJobFilter.faculty.identifier,
          text: _selectedJobFilter.jobTitle ?? '',
          country: _selectedJobFilter.country ?? '',
          type: _selectedJobFilter.jobTypes == null
              ? null
              : jobTypeListToIdList(_selectedJobFilter.jobTypes),
          industry: _selectedJobFilter.industries == null
              ? null
              : jobIndustryListToIdList(_selectedJobFilter.industries),
        );

        // Set the favorite state for all jobs being loaded from the backend
        // and also being part of the favourites list
        _loadedJobItems = _markFavoriteJobs(backendJobItems, _favoriteJobItems);
      } else if (event is UpdateJobMarket) {
        _selectedJobFilter = JobFilter(
          jobTitle: event.jobTitle,
          jobTypes: event.types,
          industries: event.industries,
          faculty: event.faculty,
          country: event.country,
        );
        _updateSelectedJobFilter();
        // Load the data from the backend using the search parameters set
        // in the event
        final jobItems = await _jobMarketRepository.getJobs(
          faculty: event.faculty == null ? '' : event.faculty.identifier,
          type: event.types == null ? null : jobTypeListToIdList(event.types),
          industry: event.industries == null
              ? null
              : jobIndustryListToIdList(event.industries),
          text: event.jobTitle ?? '',
          country: event.country ?? '',
          company: event.company ?? '',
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
      emit(
        JobMarketLoaded(
          _loadedJobItems,
          _favoriteJobItems,
          newItemCount,
          _selectedJobFilter,
          _jobFilterOptions,
        ),
      );
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading job market data.', error, stacktrace);
      emit(JobMarketLoadingError());
    }
  }

  Future<JobFilter> _loadSelectedFilter() async {
    final filter = await _jobMarketSelectedFilterStore.getAll();
    if (filter.isNotEmpty) {
      return filter[0];
    } else {
      return JobFilter();
    }
  }

  void _updateSelectedJobFilter() {
    unawaited(_jobMarketSelectedFilterStore.update(_selectedJobFilter));
  }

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
