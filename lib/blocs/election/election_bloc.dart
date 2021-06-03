import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/repositories/election_repository.dart';

import 'election_event.dart';
import 'election_state.dart';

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
        ElectionInfo info = await _electionRepository.fetchElectionInfo();
        yield ElectionLoaded(info);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
        yield ElectionLoadingError();
      }
    } else if (event is UpdateElection) {
      try {
        ElectionInfo info = await _electionRepository.fetchElectionInfo();
        yield ElectionLoaded(info);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
        yield ElectionLoadingError();
      }
    }
  }
}
