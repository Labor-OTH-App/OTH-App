import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oth_app/data/job_market_job_filter_store.dart';

import 'package:oth_app/data/job_market_store.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/repositories/job_market_repository.dart';

import 'job_market_event.dart';
import 'job_market_state.dart';

class JobMarketBloc extends Bloc<JobMarketEvent, JobMarketState> {

  JobMarketRepository _jobMarketRepository;
  JobMarketStore _jobMarketStore;
  JobMarketJobFilterStore _jobMarketJobFilterStore;

  JobMarketBloc() {
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketStore = JobMarketStore.instance;
    _jobMarketJobFilterStore = JobMarketJobFilterStore.instance;
  }

  @override
  JobMarketState get initialState => JobMarketUninitialized();

  @override
  Stream<JobMarketState> mapEventToState(JobMarketEvent event) async* {
    if (event is InitJobMarket) {
      yield JobMarketLoading();
      try {
        List<JobItem> jobItems = await _jobMarketStore.getAll();
        JobFilter jobFilter = (await _jobMarketJobFilterStore.getAll())[0];
        if(jobItems.length > 0){
          yield JobMarketLoaded(jobItems, jobFilter);
        }
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
      try {
        List<JobItem> jobItems = await _loadJobItems();
        JobFilter jobFilter = await _getJobFilter();
        yield JobMarketLoading();
        yield JobMarketLoaded(jobItems, jobFilter);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    } else if (event is UpdateJobMarket) {
      try {
        List<JobItem> jobItems = await _loadJobItems();
        JobFilter jobFilter = await _getJobFilter();
        yield JobMarketLoading();
        yield JobMarketLoaded(jobItems, jobFilter);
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

  Future<JobFilter> _getJobFilter() async {
    List<JobFilter> jobFilter =[];
    jobFilter.add(await _jobMarketRepository.getJobMarketInformation());

    JobMarketJobFilterStore.instance.getAll();
    return jobFilter[0];
  }

}