import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/event.dart';
import 'package:sembast/sembast.dart';

class EventStore {
  static const NAME = "events";

  final _eventStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  EventStore._();

  factory EventStore() => _singleton;
  static final _singleton = EventStore._();


  Future insert(List<Event> events) async {
    for (Event event in events) {
      if(event.eventType == 'seriesMaster'){
        // delete all occurrences
        List<Event> toDelete = await getAllOccurrencesOfMaster(event.eventId);
        for(Event occurrence in toDelete)
          await delete(occurrence.eventId);
      } else {
        await _eventStore.add(await _db, event.toMap());
      }
    }
    print('inserted ${events.length} events into db');
  }

  Future update(List<Event> events) async {
    Database db = await _db;
    await db.transaction((txn) async {
      await _eventStore.delete(txn);

      for (Event event in events){
        await _eventStore.add(txn, event.toMap());
      }
    });
    print('updated db');
  }

  Future delete(String eventId) async {
    final finder = Finder(filter: Filter.matches('eventId', eventId));
    int result = await _eventStore.delete(
        await _db,
        finder: finder
    );
    print(result);
    if(result == 0) {
      final finder = Finder(filter: Filter.matches('masterId', eventId));
      await _eventStore.delete(
          await _db,
          finder: finder
      );
    }
  }

  Future deleteAll() async {
    await _eventStore.delete(await _db);
  }

  Future<List<Event>> getAll() async {
    final recordSnapshots = await _eventStore.find(await _db);

    return _sortEvents(recordSnapshots.map((snapshot) {
      final event = Event.fromJson(snapshot.value);
      return event;
    }).toList());
  }

  Future<List<Event>> getSearchedEvents(String searchTerm) async {
    final finder = Finder(filter: Filter.custom((snapshot) {
      return Event.fromJson(snapshot.value).name.toLowerCase().contains(searchTerm.toLowerCase());
    }));
    final recordSnapshots = await _eventStore.find(
        await _db,
        finder: finder
    );

    return _sortEvents(recordSnapshots.map((snapshot) {
      final event = Event.fromJson(snapshot.value);
      return event;
    }).toList());
  }

  Future<List<Event>> getFilteredEventsOfMonth(DateTime date, List<String> categories) async {
    final finder = Finder(filter: Filter.and([
      Filter.matches('startTime', date.toIso8601String().substring(0, 7)),
      Filter.custom((snapshot) {
        return Event.fromJson(snapshot.value).categories.any((category) {
          return categories.contains(category);
        });
      }),
    ]));
    final recordSnapshots = await _eventStore.find(
        await _db,
        finder: finder
    );

    print('get events of month from db');
    return _sortEvents(recordSnapshots.map((snapshot) {
      final event = Event.fromJson(snapshot.value);
      return event;
    }).toList());

  }

  Future<List<Event>> getEventsOfMonth(DateTime date) async {
    final finder = Finder(filter: Filter.matches('startTime', date.toIso8601String().substring(0, 7)));
    final recordSnapshots = await _eventStore.find(
        await _db,
        finder: finder
    );

    print('get events of month from db');
    return _sortEvents(recordSnapshots.map((snapshot) {
      final event = Event.fromJson(snapshot.value);
      return event;
    }).toList());
  }

  Future<List<Event>> getAllOccurrencesOfMaster(String masterId) async {
    final finder = Finder(filter: Filter.matches('masterId', masterId));
    final recordSnapshots = await _eventStore.find(
        await _db,
        finder: finder
    );

    return recordSnapshots.map((snapshot) {
      final event = Event.fromJson(snapshot.value);
      return event;
    }).toList();
  }

  List<Event> _sortEvents(List<Event> events) {
    events.sort((a, b) {
      return a.startTime.compareTo(b.startTime);
    });
    return events;
  }
}