import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/news_feed_store.dart';
import 'package:oth_app/helpers/news_feed/rss_feed_helpers.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/repositories/faculty_repository.dart';
import 'package:oth_app/screens/news_feed/rss_feed_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NewsFeedBloc extends Bloc<NewsFeedEvent, NewsFeedState> {
  static const int _fliterMonthsFuture = 3;

  FacultyRepository _facultyRepository;
  FacultyStore _facultyStore;
  NewsFeedStore _newsFeedStore;

  NewsFeedBloc() {
    _facultyRepository = FacultyRepository.instance;
    _facultyStore = FacultyStore.instance;
    _newsFeedStore = NewsFeedStore.instance;
  }

  @override
  NewsFeedState get initialState => NewsFeedUninitialized();

  @override
  Stream<NewsFeedState> mapEventToState(NewsFeedEvent event) async* {
    DateTime lastDate = await RssFeedScreen.getLastVisitedDate();
    if (event is InitNewsFeed) {
      yield NewsFeedLoading();
      try {
        List<Faculty> faculties = await _facultyStore.getAll();
        List<FeedItem> feedItems = await _newsFeedStore.getAll();
        List<Feed> additionalFeeds = await _getAdditionalSelectedFeeds();
        int newItemCount = _calcNewItemCount(feedItems, lastDate);
        if (faculties.isNotEmpty || feedItems.isNotEmpty) {
          yield NewsFeedLoaded(
              faculties, additionalFeeds, feedItems, newItemCount);
        }
      } on Exception catch (error, stacktrace) {
        yield NewsFeedLoading();
        yield NewsFeedFailed();
        AppLogger.e('Error while loading news feed.', error, stacktrace);
      }
      try {
        List<Faculty> faculties = await _facultyRepository.getAll();
        List<Feed> additionalFeeds = await _getAdditionalSelectedFeeds();
        List<FeedItem> feedItems =
            await _loadFeedItems(faculties, additionalFeeds);
        int newItemCount = _calcNewItemCount(feedItems, lastDate);
        yield NewsFeedLoading();
        yield NewsFeedLoaded(
            faculties, additionalFeeds, feedItems, newItemCount);
      } on Exception catch (error, stacktrace) {
        yield NewsFeedLoading();
        yield NewsFeedFailed();
        AppLogger.e('Error while loading news feed.', error, stacktrace);
      }
    } else if (event is UpdateNewsFeed) {
      try {
        List<Faculty> faculties = await _facultyStore.getAll();
        List<Feed> additionalFeeds = await _getAdditionalSelectedFeeds();
        additionalFeeds ??= List.empty();
        List<FeedItem> feedItems =
            await _loadFeedItems(faculties, additionalFeeds);
        int newItemCount = _calcNewItemCount(feedItems, lastDate);
        yield NewsFeedLoading();
        yield NewsFeedLoaded(
            faculties, additionalFeeds, feedItems, newItemCount);
        List<Faculty> detailedFaculties = [];
        for (final Faculty f in faculties) {
          if (f.selectedInFeed) {
            Faculty faculty =
                await _facultyRepository.getFacultyById(f.identifier);
            faculty.selectedInFeed = true;
            detailedFaculties.add(faculty);
          } else {
            f.professors = null;
            f.semesters = null;
            detailedFaculties.add(f);
          }
        }
        for (final Feed f in additionalFeeds) {
          if (f.selected != null && f.selected) {
            f.selected = true;
          }
        }
        await _facultyStore.update(detailedFaculties, saveFeedSelection: false);
        yield NewsFeedLoading();
        yield NewsFeedLoaded(
            detailedFaculties, additionalFeeds, feedItems, newItemCount);
      } on Exception catch (error, stacktrace) {
        yield NewsFeedLoading();
        yield NewsFeedFailed();
        AppLogger.e('Error while updating news feed.', error, stacktrace);
      }
    } else if (event is UpdateDateNewsFeed) {
      try {
        List<Faculty> tmpFaculties = state.myFaculties;
        List<FeedItem> tmpItems = state.myItems;
        List<Feed> tmpAdditionalFeeds = state.myAdditionalFeeds;
        int newItemCount = _calcNewItemCount(tmpItems, lastDate);
        yield NewsFeedLoading();
        yield NewsFeedLoaded(
            tmpFaculties, tmpAdditionalFeeds, tmpItems, newItemCount);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating news feed.', error, stacktrace);
        yield NewsFeedLoading();
        yield NewsFeedFailed();
      }
    }
  }

  Future<List<FeedItem>> _loadFeedItems(
      List<Faculty> faculties, List<Feed> additionalFeeds) async {
    List<FeedItem> feedItems = [];
    for (final Faculty f in faculties) {
      if (f.selectedInFeed) {
        for (final Feed feed in f.feeds) {
          feedItems
              .addAll(await RssFeedHelpers().getFeed(feed.rssUrl, f.color));
        }
      }
    }
    for (final Faculty f in faculties) {
      if (f.name != 'Alumni') {
        if (f.selectedInFeed) {
          feedItems.addAll(await RssFeedHelpers()
              .getFeed(RssFeedHelpers.studiumUrl, Colors.black));
          break;
        }
      }
    }

    if (additionalFeeds != null) {
      for (final Feed f in additionalFeeds) {
        if (f.selected != null && f.selected) {
          feedItems
              .addAll(await RssFeedHelpers().getFeed(f.rssUrl, Colors.black));
        }
      }
    }

    feedItems = _filterFeedItemsByDate(feedItems);
    _newsFeedStore.update(feedItems);
    return feedItems;
  }

  Future<List<Feed>> _getAdditionalSelectedFeeds() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> additionalFeedsStringList = [];
    additionalFeedsStringList = prefs.getStringList('selected_feeds');
    List<Feed> allAdditionalFeeds = RssFeedHelpers().getAdditionalFeeds();
    List<Feed> additionalFeeds = [];
    if (additionalFeedsStringList != null) {
      for (final String f in additionalFeedsStringList) {
        for (final Feed feed in allAdditionalFeeds) {
          if (feed.alias == f) {
            feed.selected = true;
            additionalFeeds.add(feed);
          }
        }
      }
    }
    return additionalFeeds;
  }

  /// Filters out all feedItems after the _fliterMonthsFuture range
  List<FeedItem> _filterFeedItemsByDate(List<FeedItem> feedItems) {
    var currentDate = DateTime.now();
    var maxFilterDate =
        DateTime(currentDate.year, currentDate.month + _fliterMonthsFuture);
    var filteredFeedItems = feedItems
        .where((feedItem) => feedItem.date.isBefore(maxFilterDate))
        .toList();
    filteredFeedItems.sort((item1, item2) => item2.date.compareTo(item1.date));

    return filteredFeedItems;
  }

  int _calcNewItemCount(List<FeedItem> feedItems, DateTime lastDate) {
    // set new item count
    var newItemCount = 0;
    for (final item in feedItems) {
      //TODO: clarify if items should have a date in the future and not the upload date!?
      if (item.date.isAfter(lastDate) && !item.date.isAfter(DateTime.now())) {
        newItemCount++;
      }
    }
    return newItemCount;
  }
}
