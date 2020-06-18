import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:sembast/sembast.dart';

class EventCategoriesStore {
  static const NAME = "event_categories_store";

  final _eventCategoriesStore = intMapStoreFactory.store(NAME);
  Future<Database> get _db async => await AppDatabase.instance.database;

  static final instance = EventCategoriesStore._();
  EventCategoriesStore._();

  Future update(List<EventCategory> categories, {bool saveSelection}) async {
    if(saveSelection) {
      List<EventCategory> savedCategories = await getAll();
      for (EventCategory category in savedCategories) {
        int index = categories.indexWhere((f) =>
        f.name == category.name);
        if (category.isSelected) {
          categories[index].isSelected = true;
        } else {
          categories[index].isSelected = false;
        }
      }
    }
    Database db = await _db;
    await db.transaction((txn) async {
      await _eventCategoriesStore.delete(txn);

      for (EventCategory category in categories){
        await _eventCategoriesStore.add(txn, category.toMap());
      }
    });
  }

  Future deleteAll() async {
    await _eventCategoriesStore.delete(await _db);
  }

  Future<List<EventCategory>> getAll() async {
    final recordSnapshots = await _eventCategoriesStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final category = EventCategory.fromJson(snapshot.value);
      return category;
    }).toList();
  }
}