import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oth_app/data/job_market/job_market_favorite_jobs_store.dart';
import 'package:oth_app/data/job_market/job_market_job_filter_store.dart';

import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/repositories/job_market_repository.dart';

import 'job_market_event.dart';
import 'job_market_state.dart';

class JobMarketBloc extends Bloc<JobMarketEvent, JobMarketState> {
  JobMarketRepository _jobMarketRepository;
  JobMarketJobFilterStore _jobMarketJobFilterStore;
  JobMarketFavoriteJobsStore _jobMarketFavoriteJobsStore;

  // In memory version of the data
  List<JobItem> _loadedJobItems;
  List<JobItem> _favouriteJobItems;
  JobFilter _jobFilter;

  JobMarketBloc() {
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketJobFilterStore = JobMarketJobFilterStore.instance;
    _jobMarketFavoriteJobsStore = JobMarketFavoriteJobsStore.instance;

    _loadedJobItems = [];
    _favouriteJobItems = [];
    _jobFilter = JobFilter();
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
        this._jobFilter = await  _getJobFilter();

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

      yield JobMarketLoaded(this._loadedJobItems, this._favouriteJobItems, this._jobFilter);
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


  Future<JobFilter> _getJobFilter() async {
    List<JobFilter> jobFilter = [];
    jobFilter.add(await _jobMarketRepository.getJobMarketInformation());

    JobMarketJobFilterStore.instance.getAll();
    return jobFilter[0];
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
}
