import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/meta/meta_event.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/job_market/job_market_selected_filter_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/meta/meta_data.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:oth_app/services/meta_service.dart';

class MetaDataBloc extends Bloc<MetaDataEvent, MetaDataState> {
  MetaDataBloc() : super(MetaDataUninitialized()) {
    _metaDataService = MetaDataService();
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketSelectedFilterStore = JobMarketSelectedFilterStore.instance;

    _selectedJobFilter = JobFilter(
      jobTitle: '',
      jobTypes: <JobType>[],
      country: '',
      industries: <JobIndustry>[],
    );

    on<MetaDataEvent>(_mapMetaDataEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitMetaData>(_mapInitMetaDataToState);
    on<UpdateSelectedJobFilter>(_mapUpdateSelectedJobFilter);
    */
  }

  MetaDataService _metaDataService;
  JobMarketRepository _jobMarketRepository;
  JobMarketSelectedFilterStore _jobMarketSelectedFilterStore;

  JobFilter _selectedJobFilter;

  Future<void> _mapMetaDataEventToState(
    MetaDataEvent event,
    Emitter<MetaDataState> emit,
  ) async {
    try {
      MetaData metaData;
      JobFilterOptions jobFilterOptions;
      emit(MetaDataLoading());
      if (event is InitMetaData) {
        metaData = await _metaDataService.getMetaData();
        jobFilterOptions = await _jobMarketRepository.getJobMarketInformation()
          ..faculties = await FacultyStore.instance.getAll();
        _selectedJobFilter = await _loadSelectedFilter();
      } else if (event is UpdateSelectedJobFilter) {
        _updateSelectedJobFilter(event.jobFilter);
        _selectedJobFilter = event.jobFilter;
      }
      emit(MetaDataLoaded(metaData, jobFilterOptions, _selectedJobFilter));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading meta data.', error, stacktrace);
      emit(MetaDataLoading());
      emit(MetaDataLoadingError());
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitMetaDataToState(
    InitMetaData event,
    Emitter<MetaDataState> emit,
  ) async {
    emit(MetaDataLoading());
    try {
      final metaData = await _metaDataService.getMetaData();
      final jobFilterOptions =
          await _jobMarketRepository.getJobMarketInformation()
            ..faculties = await FacultyStore.instance.getAll();
      _selectedJobFilter = await _loadSelectedFilter();

      emit(MetaDataLoaded(metaData, jobFilterOptions, _selectedJobFilter));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading meta data.', error, stacktrace);
      emit(MetaDataLoadingError());
    }
  }

  Future<void> _mapUpdateSelectedJobFilter(
    UpdateSelectedJobFilter event,
    Emitter<MetaDataState> emit,
  ) async {
    emit(MetaDataLoading());
    try {
      final metaData = await _metaDataService.getMetaData();
      final jobFilterOptions =
          await _jobMarketRepository.getJobMarketInformation()
            ..faculties = await FacultyStore.instance.getAll();
      _updateSelectedJobFilter(event.jobFilter);
      _selectedJobFilter = event.jobFilter;

      emit(MetaDataLoaded(metaData, jobFilterOptions, _selectedJobFilter));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while updating selected job filter.',
        error,
        stacktrace,
      );
      emit(MetaDataLoadingError());
    }
  }
  */

  Future<JobFilter> _loadSelectedFilter() async {
    final filter = await _jobMarketSelectedFilterStore.getAll();
    if (filter.isNotEmpty) {
      return filter[0];
    } else {
      return JobFilter();
    }
  }

  void _updateSelectedJobFilter(JobFilter jobFilter) {
    unawaited(_jobMarketSelectedFilterStore.update(jobFilter));
  }
}
