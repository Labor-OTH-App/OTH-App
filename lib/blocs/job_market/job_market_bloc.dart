import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oth_app/data/job_market/job_market_favorite_jobs_store.dart';
import 'package:oth_app/data/job_market/job_market_job_filter_store.dart';

import 'package:oth_app/data/job_market/job_market_store.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/repositories/job_market_repository.dart';

import 'job_market_event.dart';
import 'job_market_state.dart';

class JobMarketBloc extends Bloc<JobMarketEvent, JobMarketState> {
  JobMarketRepository _jobMarketRepository;
  JobMarketStore _jobMarketStore;
  JobMarketJobFilterStore _jobMarketJobFilterStore;
  JobMarketFavoriteJobsStore _jobMarketFavoriteJobsStore;

  JobMarketBloc() {
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketStore = JobMarketStore.instance;
    _jobMarketJobFilterStore = JobMarketJobFilterStore.instance;
    _jobMarketFavoriteJobsStore = JobMarketFavoriteJobsStore.instance;
  }

  @override
  JobMarketState get initialState => JobMarketUninitialized();

  @override
  Stream<JobMarketState> mapEventToState(JobMarketEvent event) async* {
    if (event is InitJobMarket) {
      yield JobMarketLoading();
      try {
        List<JobItem> jobItems = await _jobMarketStore.getAll();
        List<JobItem> favoriteJobItems = await _loadFavoriteJobItems();
        JobFilter jobFilter;

        jobItems = _markFavoriteJobs(jobItems, favoriteJobItems);

        var temp = (await _jobMarketJobFilterStore.getAll());

        if (temp.length > 0)
          jobFilter = temp[0];
        else
          jobFilter = await _getJobFilter();

        if (jobItems.length > 0) {
          yield JobMarketLoaded(jobItems, favoriteJobItems, jobFilter);
        }
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }

      yield JobMarketLoading();
      try {
        List<JobItem> jobItems = await _loadJobItems();
        List<JobItem> favoriteJobItems = await _loadFavoriteJobItems();
        JobFilter jobFilter = await _getJobFilter();

        jobItems = _markFavoriteJobs(jobItems, favoriteJobItems);

        yield JobMarketLoaded(jobItems, favoriteJobItems, jobFilter);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    } else if (event is UpdateJobMarket) {
      yield JobMarketLoading();
      try {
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
        await _jobMarketStore.update(jobItems);
        List<JobItem> favoriteJobItems = await _loadFavoriteJobItems();
        JobFilter jobFilter = await _getJobFilter();

        jobItems = _markFavoriteJobs(jobItems, favoriteJobItems);

        yield JobMarketLoaded(jobItems, favoriteJobItems, jobFilter);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    } else if (event is UpdateFavoriteJobs) {
      yield JobMarketLoading();
      try {
        List<JobItem> jobItems = await _jobMarketStore.getAll();
        await _jobMarketFavoriteJobsStore.updateFavoriteJob(event.jobItem);
        List<JobItem> favoriteJobItems = await _loadFavoriteJobItems();
        JobFilter jobFilter = await _getJobFilter();

        jobItems = _markFavoriteJobs(jobItems, favoriteJobItems);

        yield JobMarketLoaded(jobItems, favoriteJobItems, jobFilter);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
  }

  Future<List<JobItem>> _loadJobItems() async {
    List<JobItem> jobItems = [];

    jobItems.addAll(await _jobMarketRepository.getJobs());

    //jobItems.sort((item1, item2) => item2.date.compareTo(item1.date));
    _jobMarketStore.update(jobItems);
    return jobItems;
  }

  Future<List<JobItem>> _loadFavoriteJobItems() async {
    List<JobItem> favoriteJobItems = [];

    favoriteJobItems = await _jobMarketFavoriteJobsStore.getAll();
    _jobMarketFavoriteJobsStore.update(favoriteJobItems);
    return favoriteJobItems;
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
