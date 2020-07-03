import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/data/roomfinder_store.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/repositories/roomfinder_repository.dart';

class RoomFinderBloc extends Bloc<RoomFinderEvent, RoomFinderState> {

  RoomFinderStore _roomFinderStore;
  RoomFinderRepository _roomFinderRepository;

  RoomFinderBloc() {
    _roomFinderStore = RoomFinderStore.instance;
    _roomFinderRepository = RoomFinderRepository.instance;
  }

  @override
  RoomFinderState get initialState => RoomFinderUninitialized();

  @override
  Stream<RoomFinderState> mapEventToState(RoomFinderEvent event) async* {
    if(event is InitRoomFinder) {
      yield RoomFinderLoading();
      try {
        List<Room> rooms = await _roomFinderStore.getAll();
        if (rooms.length > 0) {
          List<String> filters = await _getFilters();
          yield RoomFinderLoaded(rooms, filters);
        }
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }

      try {
        List<Room> rooms = await _roomFinderRepository.getAll();
        List<String> filters = await _getFilters();
        yield RoomFinderLoading();
        yield RoomFinderLoaded(rooms, filters);

      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
    if(event is UpdateRoomFinder) {
      try {
        List<Room> rooms = await _roomFinderRepository.getAll();
        List<String> filters = await _getFilters();
        yield RoomFinderLoading();
        yield RoomFinderLoaded(rooms, filters);

      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
  }

  Future<List<String>> _getFilters() async {
    List<EventCategory> categories = await CalendarCategoriesStore.instance.getAll();
    List<String> filters = [];
    if(categories.length > 0) {
      for(EventCategory category in categories) {
        if(category.isSelected)
          filters.add(category.name);
      }
    }
    return filters;
  }
}