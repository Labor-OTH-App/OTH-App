import 'dart:async';

import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:sembast/sembast.dart';

class CalendarStore {
  static const name = 'calendar_store';

  final _calendarStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  static final instance = CalendarStore._();

  CalendarStore._();

  Future<void> insert(List<Event> events) async {
    for (final Event event in events) {
      if (event.eventType == 'seriesMaster') {
        // delete all events of master
        await delete(event.eventId);
      } else if (event.eventType == 'update') {
        await delete(event.eventId);
        await _calendarStore.add(await _db, event.toMap());
      } else {
        await _calendarStore.add(await _db, event.toMap());
      }
    }
    AppLogger.d('inserted ${events.length} events into db');
  }

  Future<void> update(List<Event> events) async {
    final Database db = await _db;
    await db.transaction((txn) async {
      await _calendarStore.delete(txn);

      for (final Event event in events) {
        await _calendarStore.add(txn, event.toMap());
      }
    });
  }

  Future<void> delete(String eventId) async {
    final finder = Finder(filter: Filter.matches('eventId', eventId));
    await _calendarStore.delete(await _db, finder: finder);
    final masterFinder = Finder(filter: Filter.matches('masterId', eventId));
    await _calendarStore.delete(await _db, finder: masterFinder);
  }

  Future<void> deleteAll() async {
    await _calendarStore.delete(await _db);
  }

  Future<List<Event>> getAll() async {
    final recordSnapshots = await _calendarStore.find(await _db);

    return _sortEvents(
      recordSnapshots.map((snapshot) {
        final event = Event.fromJson(snapshot.value);
        return event;
      }).toList(),
    );
  }

  Future<List<Event>> getSearchedEvents(String searchTerm) async {
    final finder = Finder(
      filter: Filter.custom(
        (snapshot) => Event.fromJson(snapshot.value)
            .name
            .toLowerCase()
            .contains(searchTerm.toLowerCase()),
      ),
    );
    final recordSnapshots =
        await _calendarStore.find(await _db, finder: finder);

    return _sortEvents(
      recordSnapshots.map((snapshot) {
        final event = Event.fromJson(snapshot.value);
        return event;
      }).toList(),
    );
  }

  List<Event> _sortEvents(List<Event> events) {
    events.sort((a, b) => a.startTime.compareTo(b.startTime));
    return events;
  }
}
