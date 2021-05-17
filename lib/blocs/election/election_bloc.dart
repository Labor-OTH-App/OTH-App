
import 'package:flutter_bloc/flutter_bloc.dart';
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
    try {
      yield ElectionLoading();
      if (event is InitElection) {
        List electionTypes = await _electionRepository.fetchElectionTypes();

        yield ElectionLoaded(electionTypes);
      }
    }
    catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      yield ElectionLoadingError();
    }
  }

}