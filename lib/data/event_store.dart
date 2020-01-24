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
      int i = await _eventStore.add(await _db, event.toMap());
      print('inserted into db: ' + '${event.toMap()}');
      print('result: ' + i.toString());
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

  Future delete(Event event) async {
    final finder = Finder(filter: Filter.matches('id', event.eventId));
    await _eventStore.delete(
        await _db,
        finder: finder
    );
  }

  Future deleteAll() async {
    await _eventStore.delete(await _db);
  }

  Future<List<Event>> getAll() async {
    final recordSnapshots = await _eventStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final event = Event.fromJson(snapshot.value);
      return event;
    }).toList();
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
    return recordSnapshots.map((snapshot) {
      final event = Event.fromJson(snapshot.value);
      return event;
    }).toList();
  }

  Future<List<Event>> getEventsOfMonth(DateTime date) async {
    final finder = Finder(filter: Filter.matches('startTime', date.toIso8601String().substring(0, 7)));
    final recordSnapshots = await _eventStore.find(
        await _db,
        finder: finder
    );

    print('get events of month from db');
    return recordSnapshots.map((snapshot) {
      final event = Event.fromJson(snapshot.value);
      return event;
    }).toList();
  }
}