import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/job_market/job_market_favorite_jobs_store.dart';
import 'package:oth_app/data/job_market/job_market_selected_filter_store.dart';

import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
import 'package:oth_app/repositories/job_market_repository.dart';

import 'job_market_event.dart';
import 'job_market_state.dart';

class JobMarketBloc extends Bloc<JobMarketEvent, JobMarketState> {
  JobMarketRepository _jobMarketRepository;
  JobMarketFavoriteJobsStore _jobMarketFavoriteJobsStore;
  JobMarketSelectedFilterStore _jobMarketSelectedFilterStore;
  FacultyStore _facultyStore;

  // In memory version of the data
  List<JobItem> _loadedJobItems;
  List<JobItem> _favouriteJobItems;
  JobFilterOptions _jobFilterOptions;
  JobFilter _selectedJobFilter;

  JobMarketBloc() {
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketFavoriteJobsStore = JobMarketFavoriteJobsStore.instance;
    _jobMarketSelectedFilterStore = JobMarketSelectedFilterStore.instance;
    _facultyStore = FacultyStore.instance;


    _loadedJobItems = [];
    _favouriteJobItems = [];
    _jobFilterOptions = JobFilterOptions(
      industries: [],
      companies: [],
      countries: [],
      jobTypes: [],
      faculties: [],
    );
    _selectedJobFilter = JobFilter(
      faculty: null,
      company: null,
      country: null,
      jobType: null,
      industry: null,
    );
  }

  @override
  JobMarketState get initialState => JobMarketUninitialized();

  @override
  Stream<JobMarketState> mapEventToState(JobMarketEvent event) async* {
    try {
      yield JobMarketLoading();
      if (event is InitJobMarket) {
        // Loading the data stored on the device
        this._favouriteJobItems = await _loadFavoriteJobItems();
        this._selectedJobFilter = await _loadSelectedFilter();

        var filter = await _getJobFilter();
        if(filter != null)
          this._jobFilterOptions=filter;

        // Loading the data from the backend
        var backendJobItems = await _jobMarketRepository.getJobs();

        // Set the favourite state for all jobs being loaded from the backend and also being part of the favourites list
        this._loadedJobItems = _markFavoriteJobs(backendJobItems, _favouriteJobItems);
      }
      else if (event is UpdateJobMarket) {
        // Loading the data from the backend using the search parameters set in the event
        List<JobItem> jobItems = await _jobMarketRepository.getJobs(
          faculty: event.faculty,
          type: event.type,
          industry: event.industry,
          text: event.text,
          country: event.country,
          company: event.company,
          location: event.location,
          since: event.since,
          max: event.max,
        );

        this._loadedJobItems = _markFavoriteJobs(jobItems, this._favouriteJobItems);
      }
      else if (event is UpdateFavouriteStatus) {
        _updateFavouritesList(event.jobItem);
      }
      else if (event is DeleteFavourites) {
        _deleteFavouritesList();
      }
      else if (event is UpdateSelectedJobFilter){
        _updateSelectedJobFilter(event.jobFilter);
      }

      yield JobMarketLoaded(this._loadedJobItems, this._favouriteJobItems, this._jobFilterOptions, this._selectedJobFilter);
    }
    catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      yield JobMarketFailed();
    }
  }

  Future<List<JobItem>> _loadFavoriteJobItems() async => await _jobMarketFavoriteJobsStore.getAll();
  
  void _updateFavouritesList(JobItem jobItem) {
    var favouritesIndex = this._favouriteJobItems.indexWhere((cJobItem) => cJobItem.id == jobItem.id);
    var normalIndex = this._loadedJobItems.indexWhere((cJobItem) => cJobItem.id == jobItem.id);

    if (normalIndex != -1)
      this._loadedJobItems[normalIndex].isFavorite = !this._loadedJobItems[normalIndex].isFavorite;

    if (favouritesIndex != -1)
      this._favouriteJobItems.removeAt(favouritesIndex);
    else
      this._favouriteJobItems.add(jobItem);

    this._jobMarketFavoriteJobsStore.update(this._favouriteJobItems);
  }
  
  void _deleteFavouritesList() {
    // Set isFavourite = false for each favourite that is still part of the loadedJobItems
    this._favouriteJobItems.forEach((favourite) {
      var jobItemIndex = this._loadedJobItems.indexWhere((jobItem) => jobItem.id == favourite.id);
      
      if (jobItemIndex != -1)
        this._loadedJobItems[jobItemIndex].isFavorite = false;
    });
    
    this._favouriteJobItems = [];
    this._jobMarketFavoriteJobsStore.deleteAll();
  }

  Future<JobFilterOptions> _getJobFilter() async {
    List<JobFilterOptions> filterOptions = [];
    filterOptions.add(await _jobMarketRepository.getJobMarketInformation());

    List<Faculty> faculties = await _facultyStore.getAll();

    if(filterOptions.length>0){
      filterOptions.first.faculties = faculties;
      return filterOptions.first;
    } else
      return null;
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

  Future<JobFilter> _loadSelectedFilter() async{
    List<JobFilter> filter = await _jobMarketSelectedFilterStore.getAll();
    if(filter.length>0)
      return filter[0];
    else
      return new JobFilter();
  }

  void _updateSelectedJobFilter(JobFilter jobFilter) {
    //this._jobMarketSelectedFilterStore.update(jobFilter);
  }
}
