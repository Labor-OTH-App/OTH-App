import 'dart:async';

import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/news_feed_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ClearStores {
  static const ALWAYS_CLEAR_STORES = false;
  static const BUILD_NR_AFTER_WHICH_TO_CLEAR_STORES = 0;

  static Future clearData({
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

  static Future resetStoresAfterNewVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    SharedPreferences prefs = await SharedPreferences.getInstance();

    int buildNr = int.tryParse(packageInfo.buildNumber) ?? 1;
    int lastBuildNr = prefs.getInt('lastBuildNr') ?? 0;

    if (ALWAYS_CLEAR_STORES ||
        (buildNr >= BUILD_NR_AFTER_WHICH_TO_CLEAR_STORES &&
            buildNr != lastBuildNr)) {
      await clearData(calendarEvents: true, prefs: prefs);
      AppLogger.d('cleared events and deltaToken');
    }

    prefs.setInt('lastBuildNr', buildNr);
  }
}
