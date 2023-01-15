library clear_stores;

import 'dart:async';

import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/news_feed_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

const alwaysClearStores = false;
const buildNrAfterWhichToClearStores = 0;

Future<void> clearData({
  bool calendarCategories = false,
  bool calendarEvents = false,
  bool faculties = false,
  bool newsFeed = false,
  SharedPreferences prefs,
}) async {
  if (calendarCategories) {
    await CalendarCategoriesStore.instance.deleteAll();
  }
  if (calendarEvents) {
    await CalendarStore.instance.deleteAll();
    await prefs.remove('deltaToken');
  }
  if (faculties) {
    await FacultyStore.instance.deleteAll();
  }
  if (newsFeed) {
    await NewsFeedStore.instance.deleteAll();
  }
}

Future<void> resetStoresAfterNewVersion() async {
  final PackageInfo packageInfo = await PackageInfo.fromPlatform();
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  final int buildNr = int.tryParse(packageInfo.buildNumber) ?? 1;
  final int lastBuildNr = prefs.getInt('lastBuildNr') ?? 0;

  if (alwaysClearStores ||
      (buildNr >= buildNrAfterWhichToClearStores && buildNr != lastBuildNr)) {
    await clearData(calendarEvents: true, prefs: prefs);
    AppLogger.d('cleared events and deltaToken');
  }

  unawaited(prefs.setInt('lastBuildNr', buildNr));
}
