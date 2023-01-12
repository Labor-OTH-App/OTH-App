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
  MetaDataService _metaDataService;
  JobMarketRepository _jobMarketRepository;
  JobMarketSelectedFilterStore _jobMarketSelectedFilterStore;

  MetaData metaData;
  JobFilterOptions jobFilterOptions;
  JobFilter _selectedJobFilter;

  MetaDataBloc() {
    _metaDataService = MetaDataService();
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketSelectedFilterStore = JobMarketSelectedFilterStore.instance;

    _selectedJobFilter = JobFilter(
        jobTitle: '',
        jobTypes: List<JobType>.empty(growable: true),
        faculty: null,
        country: '',
        industries: List<JobIndustry>.empty(growable: true));
  }

  @override
  MetaDataState get initialState => MetaDataUninitialized();

  @override
  Stream<MetaDataState> mapEventToState(MetaDataEvent event) async* {
    try {
      yield MetaDataLoading();
      if (event is InitMetaData) {
        metaData = await _metaDataService.getMetaData();
        jobFilterOptions = await _jobMarketRepository.getJobMarketInformation();
        jobFilterOptions.faculties = await FacultyStore.instance.getAll();
        _selectedJobFilter = await _loadSelectedFilter();
      } else if (event is UpdateSelectedJobFilter) {
        await _updateSelectedJobFilter(event.jobFilter);
        _selectedJobFilter = event.jobFilter;
      }
      yield MetaDataLoaded(metaData, jobFilterOptions, _selectedJobFilter);
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading meta data.', error, stacktrace);
      yield MetaDataLoading();
      yield MetaDataLoadingError();
    }
  }

  Future<JobFilter> _loadSelectedFilter() async {
    final List<JobFilter> filter = await _jobMarketSelectedFilterStore.getAll();
    if (filter.isNotEmpty) {
      return filter[0];
    } else {
      return JobFilter();
    }
  }

  Future<void> _updateSelectedJobFilter(JobFilter jobFilter) async {
    await _jobMarketSelectedFilterStore.update(jobFilter);
  }
}
