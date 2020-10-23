import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/meta/meta_event.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/meta/meta_data.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:oth_app/services/meta_service.dart';


class MetaDataBloc extends Bloc<MetaDataEvent, MetaDataState> {

  JobMarketRepository _jobMarketRepository;

  MetaDataBloc() {
    _jobMarketRepository = JobMarketRepository.instance;
  }

  @override
  MetaDataState get initialState => MetaDataUninitialized();

  @override
  Stream<MetaDataState> mapEventToState(MetaDataEvent event) async* {
    if(event is InitMetaData) {
      yield MetaDataLoading();
      try {
        MetaData metaData = await MetaDataService().getMetaData();
        JobFilterOptions jobFilterOptions = await _jobMarketRepository.getJobMarketInformation();
        jobFilterOptions.faculties = await FacultyStore.instance.getAll();

        yield MetaDataLoaded(metaData, jobFilterOptions);
      }
      catch (error, stacktrace) {
        print(error);
        print(stacktrace);
        yield MetaDataLoadingError();
      }
    }
  }
}