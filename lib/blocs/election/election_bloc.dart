import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/election_event.dart';
import 'package:oth_app/blocs/election/election_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/repositories/election_repository.dart';

class ElectionBloc extends Bloc<ElectionEvent, ElectionState> {
  ElectionRepository _electionRepository;

  ElectionBloc() {
    _electionRepository = ElectionRepository.instance;
  }

  @override
  ElectionState get initialState => ElectionUninitialized();

  @override
  Stream<ElectionState> mapEventToState(ElectionEvent event) async* {
    if (event is InitElection) {
      yield ElectionLoading();
      try {
        final ElectionInfo info = await _electionRepository.fetchElectionInfo();
        yield ElectionLoaded(info);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading election info.', error, stacktrace);
        yield ElectionLoadingError();
      }
    } else if (event is UpdateElection) {
      try {
        final ElectionInfo info = await _electionRepository.fetchElectionInfo();
        yield ElectionLoaded(info);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating election info.', error, stacktrace);
        yield ElectionLoadingError();
      }
    }
  }
}
