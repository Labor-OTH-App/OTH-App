import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/meta/meta_event.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/meta/meta_data.dart';
import 'package:oth_app/services/meta_service.dart';

class MetaDataBloc extends Bloc<MetaDataEvent, MetaDataState> {
  MetaDataBloc() : super(MetaDataUninitialized()) {
    _metaDataService = MetaDataService();

    on<MetaDataEvent>(_mapMetaDataEventToState);
  }

  MetaDataService _metaDataService;

  MetaData _metaData;

  Future<void> _mapMetaDataEventToState(
    MetaDataEvent event,
    Emitter<MetaDataState> emit,
  ) async {
    try {
      emit(MetaDataLoading());
      if (event is InitMetaData) {
        _metaData = await _metaDataService.getMetaData();
      }
      emit(MetaDataLoaded(_metaData));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading meta data.', error, stacktrace);
      emit(MetaDataLoadingError());
    }
  }
}
