import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/useful_links/useful_links_event.dart';
import 'package:oth_app/blocs/useful_links/useful_links_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/services/useful_links_service.dart';

/// The BloC for the useful links feature
class UsefulLinksBloc extends Bloc<UsefulLinksEvent, UsefulLinksState> {
  UsefulLinksBloc() : super(UsefulLinksUninitialized()) {
    _usefulLinksService = UsefulLinksService();

    on<UsefulLinksEvent>(_mapUsefulLinksEventToState);
  }

  UsefulLinksService _usefulLinksService;

  /// Load the useful links from the backend
  Future<void> _mapUsefulLinksEventToState(
    UsefulLinksEvent event,
    Emitter<UsefulLinksState> emit,
  ) async {
    emit(UsefulLinksLoading());
    try {
      final container = await _usefulLinksService.getUsefulLinksContainer();
      emit(UsefulLinksLoaded(container));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while loading useful links.',
        error,
        stacktrace,
      );
      emit(UsefulLinksLoadingError());
    }
  }
}
