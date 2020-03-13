import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/events/events_event.dart';
import 'package:oth_app/blocs/events/events_state.dart';
import 'package:oth_app/data/event_store.dart';
import 'package:oth_app/models/event.dart';
import 'package:oth_app/repositories/calendar_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EventsBloc extends Bloc<EventsEvent, EventsState> {

  final CalendarRepo calendarRepo;
  final EventStore eventStore;
  final CalendarBloc calendarBloc;
  final List<String> _categories = ['Fachschaftsveranstaltung', 'Fakultät A', 'Fakultät ANK', 'Fakultät Bau', 'Fakultät BW', 'Fakultät EI',
    'Fakultät IM', 'Fakultät MB', 'Fakultätsveranstaltung', 'Freizeitvergnügen', 'Gesunde Hochschule', 'Infoveranstaltung',
    'Internationals welcome', 'Party', 'Schulung/Seminar', 'Sonstiges', 'StuV', 'Vortrag'];
  List<Event> _allCachedEvents;
  List<Event> _eventsOfCurrentMonth = [];


  EventsBloc({@required this.calendarRepo, @required this.eventStore, @required this.calendarBloc})
      : assert(calendarRepo != null && eventStore != null);

  @override
  EventsState get initialState => EventsUninitialized();

  @override
  Stream<EventsState> mapEventToState(EventsEvent event) async* {
    final prefs = await SharedPreferences.getInstance();
    if(event is LoadAllEvents) {
      yield EventsLoading();
      print('trying to load events from ${event.currentMonth.toIso8601String()}');

      if(prefs.containsKey('deltaToken')) {
        print('delta token exists already');
        try {
          // get delta token
          final prefs = await SharedPreferences.getInstance();
          String deltaToken = prefs.getString('deltaToken');

          if(deltaToken != null) {
            Map<String, Object> eventsAndToken = await calendarRepo.getEvents(deltaToken);

            if(eventsAndToken != null) {
              List<Event> events = eventsAndToken['events'];
              String deltaToken = eventsAndToken['deltaToken'];

              // save new delta token
              prefs.setString('deltaToken', deltaToken);

              if(events.length != 0) {
                // store changed events locally
                await eventStore.insert(events);
                print('changed events were stored locally');
              }

              // get all events from local storage
              print('trying to get all events from local storage');
              _allCachedEvents = await eventStore.getAll();
              await _setEventsOfMonth(event.currentMonth);
              print('${_allCachedEvents.length} events loaded from local storage');

              if(_eventsOfCurrentMonth.length == 0) {
                print('no events for this month stored');
                yield EventsLoaded({}, {});
              } else {
                // calculate scrolling offsets and group events by days
                List scrollingOffsetsAndGroupedEvents = _getScrollingOffsetsAndGroupedEvents(_eventsOfCurrentMonth);

                calendarBloc.add(SetScrollingOffsets(scrollingOffsetsAndGroupedEvents[1]));
                yield EventsLoaded(scrollingOffsetsAndGroupedEvents[0], scrollingOffsetsAndGroupedEvents[1]);
              }
            } else
              throw('Events and Token is null');
          } else
            throw('Delta Token is null');
        } catch (_) {
          print('couldn\'t fetch events');
          yield NoInternetConnection();
        }
      } else {
        try {
          print('trying to get events and token from api...');
          Map<String, Object> eventsAndToken = await calendarRepo.getEvents();

          if(eventsAndToken != null) {
            print('got events and token');
            List<Event> events = eventsAndToken['events'];
            String deltaToken = eventsAndToken['deltaToken'];

            // save delta token locally
            prefs.setString('deltaToken', deltaToken);
            print('saved token with sharedPrefs');

            // save events locally
            await eventStore.insert(events);

            // get all events from local storage
            events = await eventStore.getAll();
            _allCachedEvents = events;
            await _setEventsOfMonth(event.currentMonth);

            // calculate scrolling offsets and group events by days
            List scrollingOffsetsAndGroupedEvents = _getScrollingOffsetsAndGroupedEvents(_eventsOfCurrentMonth);

            calendarBloc.add(SetScrollingOffsets(scrollingOffsetsAndGroupedEvents[1]));
            yield EventsLoaded(scrollingOffsetsAndGroupedEvents[0], scrollingOffsetsAndGroupedEvents[1]);
          } else
            throw('Events and Token is null');
        } catch (_) {
          print('couldn\'t fetch events');
          yield NoInternetConnection();
        }
      }
    }
    if(event is LoadEventsOnlyOffline) {
      yield EventsLoading();
      print('trying to get offline stored events');
      try {

        _allCachedEvents = await eventStore.getAll();
        await _setEventsOfMonth(event.startTime);

        if(_eventsOfCurrentMonth.length == 0) {
          print('no events for this month stored');
          yield EventsLoaded({}, {});
        } else {
          // calculate scrolling offsets and group events by days
          List scrollingOffsetsAndGroupedEvents = _getScrollingOffsetsAndGroupedEvents(
              _eventsOfCurrentMonth);

          calendarBloc.add(
              SetScrollingOffsets(scrollingOffsetsAndGroupedEvents[1]));
          yield EventsLoaded(scrollingOffsetsAndGroupedEvents[0],
              scrollingOffsetsAndGroupedEvents[1]);
        }
      } catch (_) {
        yield EventsLoadingError();

      }
    }
    if(event is LoadEventsOfMonth) {
      await _setEventsOfMonth(event.currentMonth);
      if(_eventsOfCurrentMonth.length == 0) {
        yield EventsLoaded({}, {});
      } else {
        // calculate scrolling offsets and group events by days
        List scrollingOffsetsAndGroupedEvents = _getScrollingOffsetsAndGroupedEvents(
            _eventsOfCurrentMonth);

        calendarBloc.add(
            SetScrollingOffsets(scrollingOffsetsAndGroupedEvents[1]));
        yield EventsLoaded(scrollingOffsetsAndGroupedEvents[0],
            scrollingOffsetsAndGroupedEvents[1]);
      }
    }
    if(event is SearchEvents) {
      yield EventsSearching();
      print('searching for events');

      try {

        List<Event> events = await eventStore.getSearchedEvents(event.searchTerm);

        if(events.length == 0) {
          print('no events found');
          yield EventsSeachResults([]);
        } else {
          yield EventsSeachResults(events);
        }
      } catch (_) {
        yield EventsLoadingError();

      }
    }
  }

  Future<void> _setEventsOfMonth(DateTime selectedDate) async {
    // check for filters
    final prefs = await SharedPreferences.getInstance();
    List<String> filters;
    if(prefs.containsKey(_categories[0])) {
      filters = _categories
          .where((category) => prefs.containsKey(category))
          .where((category) => prefs.getBool(category)).toList();
    }

    // clear current list of events
    _eventsOfCurrentMonth.clear();
    _allCachedEvents.forEach((event) {
      if(event.startTime.year == selectedDate.year && event.startTime.month == selectedDate.month) {
        if(filters != null) {
          if (event.categories.any((category) {
            return filters.contains(category);
          })) {
            _eventsOfCurrentMonth.add(event);
          }
        } else
          _eventsOfCurrentMonth.add(event);
      }
    });
  }

  List _getScrollingOffsetsAndGroupedEvents(List<Event> events) {
    List<Event> eventsOfDay = [];
    Map<DateTime, List<Event>> eventsMappedToDays = {};
    Map<DateTime, double> scrollingOffsets = {};
    double offset = 0.0;
    final double listTileHeight = 68.0;
    scrollingOffsets.addAll({DateTime.utc(events[0].startTime.year, events[0].startTime.month, events[0].startTime.day, 12) : 0.0});
    for(int i = 0; i < events.length; i++) {
      Event currentEvent = events[i];
      if(i == 0) {
        eventsOfDay.add(currentEvent);
        offset += listTileHeight;
      } else if(currentEvent.startTime.day == events[i - 1].startTime.day) {
        eventsOfDay.add(currentEvent);
        offset += listTileHeight;
      } else {
        eventsMappedToDays.addAll({events[i - 1].startTime : eventsOfDay});
        eventsOfDay = [];
        eventsOfDay.add(currentEvent);
        offset += 42;
        scrollingOffsets.addAll({DateTime.utc(currentEvent.startTime.year, currentEvent.startTime.month, currentEvent.startTime.day, 12) : offset});
        offset += listTileHeight;
      }
      if(i == events.length - 1)
        eventsMappedToDays.addAll({currentEvent.startTime : eventsOfDay});
    }
    return [eventsMappedToDays, scrollingOffsets];
  }
}