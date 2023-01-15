import 'dart:async';

import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:oth_app/services/calendar_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalendarRepository {
  CalendarStore _calendarStore;
  CalendarService _calendarService;
  CalendarCategoriesStore _calendarCategoriesStore;

  CalendarRepository._() {
    _calendarStore = CalendarStore.instance;
    _calendarService = CalendarService();
    _calendarCategoriesStore = CalendarCategoriesStore.instance;
  }

  static final CalendarRepository instance = CalendarRepository._();

  Future<List<Event>> getEvents() async {
    final prefs = await SharedPreferences.getInstance();

    List<Event> events = [];
    if (prefs.containsKey('deltaToken')) {
      events = await _calendarService.getEvents(
        deltaToken: prefs.getString('deltaToken'),
      );
    } else {
      events = await _calendarService.getEvents();
    }

    if (events.isNotEmpty) {
      await _calendarStore.insert(events);
    }

    return events = await _calendarStore.getAll();
  }

  Future<List<EventCategory>> getAllCategories() async {
    final List<EventCategory> eventCategories =
        await _calendarService.getAllCategories();

    unawaited(
      _calendarCategoriesStore.update(eventCategories, saveSelection: true),
    );

    return eventCategories;
  }
}
