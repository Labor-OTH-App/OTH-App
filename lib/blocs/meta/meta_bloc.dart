import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/blocs/meta/meta_event.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/models/meta/meta_data.dart';
import 'package:oth_app/services/meta_service.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/data/job_market/job_market_selected_filter_store.dart';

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

    _selectedJobFilter = new JobFilter(
        jobTitle: "",
        jobTypes: List<JobType>.empty(growable: true),
        faculty: null,
        country: "",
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
        this._selectedJobFilter = await _loadSelectedFilter();
      } else if (event is UpdateSelectedJobFilter) {
        _updateSelectedJobFilter(event.jobFilter);
        this._selectedJobFilter = event.jobFilter;
      }
      yield MetaDataLoaded(metaData, jobFilterOptions, _selectedJobFilter);
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      yield MetaDataLoading();
      yield MetaDataLoadingError();
    }
  }

  Future<JobFilter> _loadSelectedFilter() async {
    List<JobFilter> filter = await _jobMarketSelectedFilterStore.getAll();
    if (filter.length > 0)
      return filter[0];
    else
      return new JobFilter();
  }

  _updateSelectedJobFilter(JobFilter jobFilter) {
    this._jobMarketSelectedFilterStore.update(jobFilter);
  }
}
