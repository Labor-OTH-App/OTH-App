import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar_event.dart';
import 'package:oth_app/blocs/calendar_state.dart';
import 'package:oth_app/data/event_store.dart';
import 'package:oth_app/models/event.dart';
import 'package:oth_app/repositories/calendar_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {

  final CalendarRepo calendarRepo;
  final EventStore eventStore;
  final List<String> _categories = ['Fachschaftsveranstaltung', 'Fakultät A', 'Fakultät ANK', 'Fakultät Bau', 'Fakultät BW', 'Fakultät EI',
    'Fakultät IM', 'Fakultät MB', 'Fakultätsveranstaltung', 'Freizeitvergnügen', 'Gesunde Hochschule', 'Infoveranstaltung',
    'Internationals welcome', 'Party', 'Schulung', 'Sonstiges', 'StuV', 'Vortrag'];


  CalendarBloc({@required this.calendarRepo, @required this.eventStore})
      : assert(calendarRepo != null && eventStore != null);

  @override
  CalendarState get initialState => CalendarUninitialized();

  @override
  Stream<CalendarState> mapEventToState(CalendarEvent event) async* {
    final prefs = await SharedPreferences.getInstance();
    if(event is LoadEvents) {
      yield CalendarEventsLoading();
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

              // check for filters
              List<String> filters = _categories
                  .where((category) => prefs.containsKey(category))
                  .where((category) => prefs.getBool(category)).toList();

              // get all filtered events from local storage
              print('trying to get all events from local storage');
              events = filters.length > 0 ? await eventStore.getFilteredEventsOfMonth(event.currentMonth, filters) : await eventStore.getEventsOfMonth(event.currentMonth);
              print('${events.length} events loaded from local storage:\n${events.toString()}');

              if(events.length == 0) {
                print('no events for this month stored');
                yield CalendarEventsLoaded({}, {});
              } else {
                // calculate scrolling offsets and group events by days
                List scrollingOffsetsAndGroupedEvents = _getScrollingOffsetsAndGroupedEvents(events);

                yield CalendarEventsLoaded(scrollingOffsetsAndGroupedEvents[0], scrollingOffsetsAndGroupedEvents[1]);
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
            events = await eventStore.getEventsOfMonth(event.currentMonth);

            // calculate scrolling offsets and group events by days
            List scrollingOffsetsAndGroupedEvents = _getScrollingOffsetsAndGroupedEvents(events);

            yield CalendarEventsLoaded(scrollingOffsetsAndGroupedEvents[0], scrollingOffsetsAndGroupedEvents[1]);
          } else
            throw('Events and Token is null');
        } catch (_) {
          print('couldn\'t fetch events');
          yield NoInternetConnection();
        }
      }
    }
    if(event is LoadEventsOnlyOffline) {
      yield CalendarEventsLoading();
      print('trying to get offline stored events');
      try {

        // check for filters
        List<String> filters = _categories
            .where((category) => prefs.containsKey(category))
            .where((category) => prefs.getBool(category)).toList();

        List<Event> events = filters.length > 0 ? await eventStore.getFilteredEventsOfMonth(event.startTime, filters) : await eventStore.getEventsOfMonth(event.startTime);

        if(events.length == 0) {
          print('no events for this month stored');
          yield CalendarEventsLoaded({}, {});
        } else {
          // calculate scrolling offsets and group events by days
          List scrollingOffsetsAndGroupedEvents = _getScrollingOffsetsAndGroupedEvents(events);

          yield CalendarEventsLoaded(scrollingOffsetsAndGroupedEvents[0], scrollingOffsetsAndGroupedEvents[1]);
        }
      } catch (_) {
        yield CalendarEventsLoadingError();

      }
    }
    if(event is SearchEvents) {
      yield CalendarEventsSearching();
      print('searching for events');

      try {

        List<Event> events = await eventStore.getSearchedEvents(event.searchTerm);

        if(events.length == 0) {
          print('no events found');
          yield CalendarEventsSeachResults([]);
        } else {
          yield CalendarEventsSeachResults(events);
        }
      } catch (_) {
        yield CalendarEventsLoadingError();

      }
    }
  }

  List _getScrollingOffsetsAndGroupedEvents(List<Event> events) {
    List<Event> eventsOfDay = [];
    Map<DateTime, List<Event>> eventsMappedToDays = {};
    Map<DateTime, double> scrollingOffsets = {};
    double offset = 0.0;
    final double listTileHeight = 68.0;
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
    scrollingOffsets.addAll({DateTime.utc(events[0].startTime.year, events[0].startTime.month, events[0].startTime.day, 12) : 0.0});
    return [eventsMappedToDays, scrollingOffsets];
  }
}