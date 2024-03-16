import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/helpers/news_feed/general_feed_helper.dart'
    as genfeedhelper;
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/models/news_feed/feed_result.dart';
import 'package:oth_app/repositories/faculty_repository.dart';
import 'package:oth_app/screens/news_feed/rss_feed_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NewsFeedBloc extends Bloc<NewsFeedEvent, NewsFeedState> {
  NewsFeedBloc() : super(NewsFeedUninitialized()) {
    _facultyRepository = FacultyRepository.instance;
    _facultyStore = FacultyStore.instance;

    on<NewsFeedEvent>(_mapNewsFeedEventToState);
  }

  static const int _fliterMonthsFuture = 3;

  FacultyRepository _facultyRepository;
  FacultyStore _facultyStore;

  Future<void> _mapNewsFeedEventToState(
    NewsFeedEvent event,
    Emitter<NewsFeedState> emit,
  ) async {
    final lastDate = await RssFeedScreen.getLastVisitedDate();
    {
      // Only update the items by date
      if (event is UpdateDateNewsFeed) {
        try {
          final tmpFaculties = state.myFaculties;
          final tmpResult = state.myResult;
          final tmpAdditionalFeeds = state.myAdditionalFeeds;
          final newItemCount = _calcNewItemCount(tmpResult.items, lastDate);
          emit(
            NewsFeedLoaded(
              tmpFaculties,
              tmpAdditionalFeeds,
              tmpResult,
              newItemCount,
            ),
          );
        } on Exception catch (error, stacktrace) {
          AppLogger.e('Error while updating news feed.', error, stacktrace);
          emit(NewsFeedLoadingError());
        }
        return;
      }

      // Start loading the newsfeed
      emit(NewsFeedLoading());
      try {
        if (event is InitNewsFeed) {
          await _loadFromServer(lastDate, emit);
        } else if (event is UpdateNewsFeed) {
          await _loadFromDB(lastDate, emit);
        }
      } on Exception catch (error, stacktrace) {
        emit(NewsFeedLoadingError());
        AppLogger.e('Error while updating news feed.', error, stacktrace);
      }
    }
  }

  /// Load all selected feeds
  Future<FeedResult> _loadFeedItems(
    List<Faculty> faculties,
    List<Feed> additionalFeeds,
  ) async {
    final feedResults = <FeedResult>[];

    // Process faculty feeds
    for (final faculty in faculties) {
      if (faculty.selectedInFeed) {
        for (final feed in faculty.feeds) {
          feedResults.add(await genfeedhelper.getFeed(feed, faculty.color));
        }
      }
    }

    // Process additional feeds
    if (additionalFeeds != null) {
      for (final feed in additionalFeeds) {
        if (feed.selected != null && feed.selected) {
          feedResults.add(await genfeedhelper.getFeed(feed, Colors.black));
        }
      }
    }

    return _getFinalResult(feedResults);
  }

  /// Load the additional newsfeed selection
  Future<List<Feed>> _getAdditionalSelectedFeeds() async {
    final prefs = await SharedPreferences.getInstance();
    final additionalFeedsStringList = prefs.getStringList('selected_feeds');
    final allAdditionalFeeds = genfeedhelper.getAdditionalFeeds();
    if (additionalFeedsStringList != null) {
      for (final feedText in additionalFeedsStringList) {
        for (final feed in allAdditionalFeeds) {
          if (feed.alias == feedText) {
            feed.selected = true;
          }
        }
      }
    }
    return allAdditionalFeeds;
  }

  /// Filters out all feedItems after the _fliterMonthsFuture range
  List<FeedItem> _filterFeedItemsByDate(List<FeedItem> feedItems) {
    final currentDate = DateTime.now();
    final maxFilterDate =
        DateTime(currentDate.year, currentDate.month + _fliterMonthsFuture);
    final filteredFeedItems = feedItems
        .where((feedItem) => feedItem.date.isBefore(maxFilterDate))
        .toList()
      ..sort((item1, item2) => item2.date.compareTo(item1.date));

    return filteredFeedItems;
  }

  /// Calculate the new items count for the indicator in home screen
  int _calcNewItemCount(List<FeedItem> feedItems, DateTime lastDate) {
    // set new item count
    var newItemCount = 0;
    for (final item in feedItems) {
      // TODO(unknown): clarify if items should have a date in the future and
      // not the upload date!?
      if (item.date.isAfter(lastDate) && !item.date.isAfter(DateTime.now())) {
        newItemCount++;
      }
    }
    return newItemCount;
  }

  /// Load the newsfeed with faculties fetched from DB
  Future<void> _loadFromDB(
    DateTime lastDate,
    Emitter<NewsFeedState> emit,
  ) async {
    try {
      await _load(await _facultyStore.getAll(), lastDate, emit);
    } on Exception catch (error, stacktrace) {
      emit(NewsFeedLoadingError());
      AppLogger.e('Error while updating news feed.', error, stacktrace);
    }
  }

  /// Load the newsfeed with faculties fetched from server
  Future<void> _loadFromServer(
    DateTime lastDate,
    Emitter<NewsFeedState> emit,
  ) async {
    try {
      final savedFaculties = await _facultyStore.getAll();
      final faculties = await _facultyRepository.getAll();
      for (final faculty in faculties) {
        final savedFaculty = savedFaculties.singleWhereOrNull(
          (element) => element.identifier == faculty.identifier,
        );
        faculty.selectedInFeed = savedFaculty?.selectedInFeed ?? true;
      }
      await _load(faculties, lastDate, emit);
    } on Exception catch (error, stacktrace) {
      emit(NewsFeedLoadingError());
      AppLogger.e('Error while updating news feed.', error, stacktrace);
    }
  }

  /// Load the newsfeed
  Future<void> _load(
    List<Faculty> faculties,
    DateTime lastDate,
    Emitter<NewsFeedState> emit,
  ) async {
    try {
      final additionalFeeds = await _getAdditionalSelectedFeeds();
      final feedResult = await _loadFeedItems(faculties, additionalFeeds);
      final newItemCount = _calcNewItemCount(feedResult.items, lastDate);
      emit(
        NewsFeedLoaded(
          faculties,
          additionalFeeds,
          feedResult,
          newItemCount,
        ),
      );
    } on Exception catch (error, stacktrace) {
      emit(NewsFeedLoadingError());
      AppLogger.e('Error while updating news feed.', error, stacktrace);
    }
  }

  /// Combine all results and handle duplicate alias feeds (= feed groups)
  FeedResult _getFinalResult(List<FeedResult> results) {
    final statusMap = <Feed, FeedResultStatus>{};
    final items = <FeedItem>[];

    // Combine
    for (final result in results) {
      statusMap.addAll(result.status);
      items.addAll(result.items);
    }

    // Handle feed groups
    for (final feed in Set.of(statusMap.keys)) {
      final map = <Feed, FeedResultStatus>{feed: statusMap[feed]};
      for (final duplicate in statusMap.keys.where(
        (element) => element != feed && feed.alias == element.alias,
      )) {
        map[duplicate] = statusMap[duplicate];
      }

      // Update one feed entry to represent the whole group
      if (map.length > 1) {
        // Calculate combined status
        final feedResult = FeedResult(status: map, items: []);
        feed.rssUrl = '-MULTI-';
        statusMap.removeWhere(
          (key, value) => key != feed && key.alias == feed.alias,
        );
        statusMap[feed] = feedResult.resultStatus;
      }
    }

    return FeedResult(status: statusMap, items: _filterFeedItemsByDate(items));
  }
}
