import 'dart:async';

import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/news_feed_store.dart';
import 'package:package_info/package_info.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ClearStores {

  static const ALWAYS_CLEAR_STORES = false;
  static const BUILD_NR_AFTER_WHICH_TO_CLEAR_STORES = 0;

  static Future clearData(
      {
        bool calendarCategories = false,
        bool calendarEvents = false,
        bool faculties = false,
        bool newsFeed = false,
      }) async {
    if(calendarCategories) {
      await CalendarCategoriesStore.instance.deleteAll();
    }
    if(calendarEvents) {
      await CalendarStore.instance.deleteAll();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove("deltaToken");
    }
    if(faculties) {
      await FacultyStore.instance.deleteAll();
    }
    if(newsFeed) {
      await NewsFeedStore.instance.deleteAll();
    }
  }


  static Future resetStoresAfterNewVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    print(packageInfo.version);
    print(packageInfo.buildNumber);
    print(packageInfo.appName);
    print(packageInfo.packageName);
    int buildNr = int.parse(packageInfo.buildNumber);

    if (await needToClearStores()) {
      await clearData(calendarEvents: true);
      print("cleared events and deltaToken");
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setInt("lastBuildNr", buildNr);
  }

  static Future<bool> needToClearStores() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    int buildNumber = int.parse(packageInfo.buildNumber);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove("lastBuildNr");
    int lastBuildNr = prefs.getInt("lastBuildNr") ?? 0;
    return ALWAYS_CLEAR_STORES || (buildNumber >= BUILD_NR_AFTER_WHICH_TO_CLEAR_STORES && buildNumber != lastBuildNr);
  }
}