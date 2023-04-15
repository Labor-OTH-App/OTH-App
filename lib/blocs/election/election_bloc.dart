import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/election_event.dart';
import 'package:oth_app/blocs/election/election_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/repositories/election_repository.dart';

class ElectionBloc extends Bloc<ElectionEvent, ElectionState> {
  ElectionBloc() : super(ElectionUninitialized()) {
    _electionRepository = ElectionRepository.instance;

    on<ElectionEvent>(_mapElectionEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitElection>(_mapInitElectionToState);
    on<UpdateElection>(_mapUpdateElectionToState);
    */
  }

  ElectionRepository _electionRepository;

  Future<void> _mapElectionEventToState(
    ElectionEvent event,
    Emitter<ElectionState> emit,
  ) async {
    if (event is InitElection) {
      emit(ElectionLoading());
      try {
        final info = await _electionRepository.fetchElectionInfo();
        emit(ElectionLoaded(info));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading election info.', error, stacktrace);
        emit(ElectionLoadingError());
      }
    } else if (event is UpdateElection) {
      try {
        final info = await _electionRepository.fetchElectionInfo();
        emit(ElectionLoaded(info));
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating election info.', error, stacktrace);
        emit(ElectionLoadingError());
      }
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitElectionToState(
    InitElection event,
    Emitter<ElectionState> emit,
  ) async {
    emit(ElectionLoading());
    try {
      final info = await _electionRepository.fetchElectionInfo();

      emit(ElectionLoaded(info));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading election info.', error, stacktrace);
      emit(ElectionLoadingError());
    }
  }

  Future<void> _mapUpdateElectionToState(
    UpdateElection event,
    Emitter<ElectionState> emit,
  ) async {
    emit(ElectionLoading());
    try {
      final info = await _electionRepository.fetchElectionInfo();

      emit(ElectionLoaded(info));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating election info.', error, stacktrace);
      emit(ElectionLoadingError());
    }
  }
  */
}
