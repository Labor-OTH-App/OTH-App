import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/meta/meta_event.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/models/meta/meta_data.dart';
import 'package:oth_app/repositories/meta_repository.dart';


class MetaDataBloc extends Bloc<MetaDataEvent, MetaDataState> {

  MetaDataRepository _metaDataRepository;

  MetaDataBloc() {
    _metaDataRepository = MetaDataRepository.instance;
  }

  @override
  MetaDataState get initialState => MetaDataUninitialized();

  @override
  Stream<MetaDataState> mapEventToState(MetaDataEvent event) async* {

    if(event is InitMetaData) {
      yield MetaDataLoading();
      try {
        MetaData metaData = await _metaDataRepository.getMetaData();
        yield MetaDataLoading();
        yield MetaDataLoaded(metaData);

      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
        // yield MetaDataLoading();
        yield MetaDataLoadingError();
      }
    }
  }
}