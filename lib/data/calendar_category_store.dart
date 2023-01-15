import 'dart:async';
import 'package:oth_app/data/app_database.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:sembast/sembast.dart';

class CalendarCategoriesStore {
  static const name = 'calendar_categories_store';

  final _calendarCategoriesStore = intMapStoreFactory.store(name);

  Future<Database> get _db async => AppDatabase.instance.database;

  static final instance = CalendarCategoriesStore._();

  CalendarCategoriesStore._();

  Future<void> update(
    List<EventCategory> categories, {
    bool saveSelection,
  }) async {
    if (saveSelection) {
      final List<EventCategory> savedCategories = await getAll();
      for (final EventCategory category in savedCategories) {
        final int index = categories.indexWhere((f) => f.name == category.name);
        if (index != -1) {
          if (category.isSelected) {
            categories[index].isSelected = true;
          } else {
            categories[index].isSelected = false;
          }
        }
      }
    }
    final Database db = await _db;
    await db.transaction((txn) async {
      await _calendarCategoriesStore.delete(txn);

      for (final EventCategory category in categories) {
        await _calendarCategoriesStore.add(txn, category.toMap());
      }
    });
  }

  Future<void> deleteAll() async {
    await _calendarCategoriesStore.delete(await _db);
  }

  Future<List<EventCategory>> getAll() async {
    final recordSnapshots = await _calendarCategoriesStore.find(await _db);

    return recordSnapshots.map((snapshot) {
      final category = EventCategory.fromJson(snapshot.value);
      return category;
    }).toList();
  }
}
