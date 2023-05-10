import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/news_feed_store.dart';
import 'package:oth_app/helpers/news_feed/json_feed_helper.dart';
import 'package:oth_app/helpers/news_feed/rss_feed_helpers.dart';
import 'package:oth_app/helpers/news_feed/webscraping_feed_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/repositories/faculty_repository.dart';
import 'package:oth_app/screens/news_feed/rss_feed_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NewsFeedBloc extends Bloc<NewsFeedEvent, NewsFeedState> {
  NewsFeedBloc() : super(NewsFeedUninitialized()) {
  NewsFeedBloc() : super(NewsFeedUninitialized()) {
    _facultyRepository = FacultyRepository.instance;
    _facultyStore = FacultyStore.instance;
    _newsFeedStore = NewsFeedStore.instance;

    on<NewsFeedEvent>(_mapNewsFeedEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitNewsFeed>(_mapInitNewsFeedToState);
    on<UpdateNewsFeed>(_mapUpdateNewsFeedToState);
    on<UpdateDateNewsFeed>(_mapUpdateDateNewsFeedToState);
    */

    on<NewsFeedEvent>(_mapNewsFeedEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitNewsFeed>(_mapInitNewsFeedToState);
    on<UpdateNewsFeed>(_mapUpdateNewsFeedToState);
    on<UpdateDateNewsFeed>(_mapUpdateDateNewsFeedToState);
    */
  }

  static const int _fliterMonthsFuture = 3;

  FacultyRepository _facultyRepository;
  FacultyStore _facultyStore;
  NewsFeedStore _newsFeedStore;

  Future<void> _mapNewsFeedEventToState(
    NewsFeedEvent event,
    Emitter<NewsFeedState> emit,
  ) async {
  Future<void> _mapNewsFeedEventToState(
    NewsFeedEvent event,
    Emitter<NewsFeedState> emit,
  ) async {
    final lastDate = await RssFeedScreen.getLastVisitedDate();
    if (event is InitNewsFeed) {
      emit(NewsFeedLoading());
      emit(NewsFeedLoading());
      try {
        final faculties = await _facultyStore.getAll();
        final feedItems = await _newsFeedStore.getAll();
        final additionalFeeds = await _getAdditionalSelectedFeeds();
        final newItemCount = _calcNewItemCount(feedItems, lastDate);
        if (faculties.isNotEmpty || feedItems.isNotEmpty) {
          emit(
            NewsFeedLoaded(
              faculties,
              additionalFeeds,
              feedItems,
              newItemCount,
            ),
          emit(
            NewsFeedLoaded(
              faculties,
              additionalFeeds,
              feedItems,
              newItemCount,
            ),
          );
        }
      } on Exception catch (error, stacktrace) {
        emit(NewsFeedLoading());
        emit(NewsFeedLoadingError());
        emit(NewsFeedLoading());
        emit(NewsFeedLoadingError());
        AppLogger.e('Error while loading news feed.', error, stacktrace);
      }
      try {
        final faculties = await _facultyRepository.getAll();
        final additionalFeeds = await _getAdditionalSelectedFeeds();
        final feedItems = await _loadFeedItems(faculties, additionalFeeds);
        final newItemCount = _calcNewItemCount(feedItems, lastDate);
        emit(NewsFeedLoading());
        emit(
          NewsFeedLoaded(
            faculties,
            additionalFeeds,
            feedItems,
            newItemCount,
          ),
        emit(NewsFeedLoading());
        emit(
          NewsFeedLoaded(
            faculties,
            additionalFeeds,
            feedItems,
            newItemCount,
          ),
        );
      } on Exception catch (error, stacktrace) {
        emit(NewsFeedLoading());
        emit(NewsFeedLoadingError());
        emit(NewsFeedLoading());
        emit(NewsFeedLoadingError());
        AppLogger.e('Error while loading news feed.', error, stacktrace);
      }
    } else if (event is UpdateNewsFeed) {
      try {
        final faculties = await _facultyStore.getAll();
        final additionalFeeds =
            await _getAdditionalSelectedFeeds() ?? List<Feed>.empty();
        final feedItems = await _loadFeedItems(faculties, additionalFeeds);
        final newItemCount = _calcNewItemCount(feedItems, lastDate);
        emit(NewsFeedLoading());
        emit(
          NewsFeedLoaded(
            faculties,
            additionalFeeds,
            feedItems,
            newItemCount,
          ),
        emit(NewsFeedLoading());
        emit(
          NewsFeedLoaded(
            faculties,
            additionalFeeds,
            feedItems,
            newItemCount,
          ),
        );
        final detailedFaculties = <Faculty>[];
        for (final faculty in faculties) {
          if (faculty.selectedInFeed) {
            final detailedFaculty =
                await _facultyRepository.getFacultyById(faculty.identifier);
            detailedFaculty.selectedInFeed = true;
            detailedFaculties.add(detailedFaculty);
          } else {
            faculty
              ..professors = null
              ..semesters = null;
            detailedFaculties.add(faculty);
          }
        }
        for (final feed in additionalFeeds) {
          if (feed.selected != null && feed.selected) {
            feed.selected = true;
          }
        }
        await _facultyStore.update(detailedFaculties, saveFeedSelection: false);
        emit(NewsFeedLoading());
        emit(
          NewsFeedLoaded(
            detailedFaculties,
            additionalFeeds,
            feedItems,
            newItemCount,
          ),
        emit(NewsFeedLoading());
        emit(
          NewsFeedLoaded(
            detailedFaculties,
            additionalFeeds,
            feedItems,
            newItemCount,
          ),
        );
      } on Exception catch (error, stacktrace) {
        emit(NewsFeedLoading());
        emit(NewsFeedLoadingError());
        emit(NewsFeedLoading());
        emit(NewsFeedLoadingError());
        AppLogger.e('Error while updating news feed.', error, stacktrace);
      }
    } else if (event is UpdateDateNewsFeed) {
      try {
        final faculties = await _facultyRepository.getAll();
        final additionalFeeds = await _getAdditionalSelectedFeeds();
        final feedItems = await _loadFeedItems(faculties, additionalFeeds);
        final newItemCount = _calcNewItemCount(feedItems, lastDate);
        emit(NewsFeedLoading());
        emit(
          NewsFeedLoaded(
            faculties,
            additionalFeeds,
            feedItems,
            newItemCount,
          ),
        final faculties = await _facultyRepository.getAll();
        final additionalFeeds = await _getAdditionalSelectedFeeds();
        final feedItems = await _loadFeedItems(faculties, additionalFeeds);
        final newItemCount = _calcNewItemCount(feedItems, lastDate);
        emit(NewsFeedLoading());
        emit(
          NewsFeedLoaded(
            faculties,
            additionalFeeds,
            feedItems,
            newItemCount,
          ),
        );
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating news feed.', error, stacktrace);
        emit(NewsFeedLoading());
        emit(NewsFeedLoadingError());
        emit(NewsFeedLoading());
        emit(NewsFeedLoadingError());
      }
    }
  }

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitNewsFeedToState(
    InitNewsFeed event,
    Emitter<NewsFeedState> emit,
  ) async {
    emit(NewsFeedLoading());
    try {
      final lastDate = await RssFeedScreen.getLastVisitedDate();
      var faculties = await _facultyStore.getAll();
      var feedItems = await _newsFeedStore.getAll();
      var additionalFeeds = await _getAdditionalSelectedFeeds();
      var newItemCount = _calcNewItemCount(feedItems, lastDate);

      faculties = await _facultyRepository.getAll();
      additionalFeeds = await _getAdditionalSelectedFeeds();
      feedItems = await _loadFeedItems(faculties, additionalFeeds);
      newItemCount = _calcNewItemCount(feedItems, lastDate);

      emit(NewsFeedLoaded(faculties, additionalFeeds, feedItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading news feed.', error, stacktrace);
      emit(NewsFeedLoadingError());
    }
  }

  Future<void> _mapUpdateNewsFeedToState(
    UpdateNewsFeed event,
    Emitter<NewsFeedState> emit,
  ) async {
    emit(NewsFeedLoading());
    try {
      final lastDate = await RssFeedScreen.getLastVisitedDate();
      final faculties = await _facultyStore.getAll();
      final additionalFeeds =
          await _getAdditionalSelectedFeeds() ?? List<Feed>.empty();
      final feedItems = await _loadFeedItems(faculties, additionalFeeds);
      final newItemCount = _calcNewItemCount(feedItems, lastDate);
      final detailedFaculties = <Faculty>[];
      for (final faculty in faculties) {
        if (faculty.selectedInFeed) {
          final detailedFaculty =
              await _facultyRepository.getFacultyById(faculty.identifier);
          detailedFaculty.selectedInFeed = true;
          detailedFaculties.add(detailedFaculty);
        } else {
          faculty
            ..professors = null
            ..semesters = null;
          detailedFaculties.add(faculty);
        }
      }
      for (final feed in additionalFeeds) {
        if (feed.selected != null && feed.selected) {
          feed.selected = true;
        }
      }
      await _facultyStore.update(detailedFaculties, saveFeedSelection: false);

      emit(NewsFeedLoaded(faculties, additionalFeeds, feedItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating news feed.', error, stacktrace);
      emit(NewsFeedLoadingError());
    }
  }

  Future<void> _mapUpdateDateNewsFeedToState(
    UpdateDateNewsFeed event,
    Emitter<NewsFeedState> emit,
  ) async {
    emit(NewsFeedLoading());
    try {
      final lastDate = await RssFeedScreen.getLastVisitedDate();
      final faculties = await _facultyRepository.getAll();
      final additionalFeeds = await _getAdditionalSelectedFeeds();
      final feedItems = await _loadFeedItems(faculties, additionalFeeds);
      final newItemCount = _calcNewItemCount(feedItems, lastDate);

      emit(NewsFeedLoaded(faculties, additionalFeeds, feedItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating news feed date.', error, stacktrace);
      emit(NewsFeedLoadingError());
    }
  }
  */

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitNewsFeedToState(
    InitNewsFeed event,
    Emitter<NewsFeedState> emit,
  ) async {
    emit(NewsFeedLoading());
    try {
      final lastDate = await RssFeedScreen.getLastVisitedDate();
      var faculties = await _facultyStore.getAll();
      var feedItems = await _newsFeedStore.getAll();
      var additionalFeeds = await _getAdditionalSelectedFeeds();
      var newItemCount = _calcNewItemCount(feedItems, lastDate);

      faculties = await _facultyRepository.getAll();
      additionalFeeds = await _getAdditionalSelectedFeeds();
      feedItems = await _loadFeedItems(faculties, additionalFeeds);
      newItemCount = _calcNewItemCount(feedItems, lastDate);

      emit(NewsFeedLoaded(faculties, additionalFeeds, feedItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading news feed.', error, stacktrace);
      emit(NewsFeedLoadingError());
    }
  }

  Future<void> _mapUpdateNewsFeedToState(
    UpdateNewsFeed event,
    Emitter<NewsFeedState> emit,
  ) async {
    emit(NewsFeedLoading());
    try {
      final lastDate = await RssFeedScreen.getLastVisitedDate();
      final faculties = await _facultyStore.getAll();
      final additionalFeeds =
          await _getAdditionalSelectedFeeds() ?? List<Feed>.empty();
      final feedItems = await _loadFeedItems(faculties, additionalFeeds);
      final newItemCount = _calcNewItemCount(feedItems, lastDate);
      final detailedFaculties = <Faculty>[];
      for (final faculty in faculties) {
        if (faculty.selectedInFeed) {
          final detailedFaculty =
              await _facultyRepository.getFacultyById(faculty.identifier);
          detailedFaculty.selectedInFeed = true;
          detailedFaculties.add(detailedFaculty);
        } else {
          faculty
            ..professors = null
            ..semesters = null;
          detailedFaculties.add(faculty);
        }
      }
      for (final feed in additionalFeeds) {
        if (feed.selected != null && feed.selected) {
          feed.selected = true;
        }
      }
      await _facultyStore.update(detailedFaculties, saveFeedSelection: false);

      emit(NewsFeedLoaded(faculties, additionalFeeds, feedItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating news feed.', error, stacktrace);
      emit(NewsFeedLoadingError());
    }
  }

  Future<void> _mapUpdateDateNewsFeedToState(
    UpdateDateNewsFeed event,
    Emitter<NewsFeedState> emit,
  ) async {
    emit(NewsFeedLoading());
    try {
      final lastDate = await RssFeedScreen.getLastVisitedDate();
      final faculties = await _facultyRepository.getAll();
      final additionalFeeds = await _getAdditionalSelectedFeeds();
      final feedItems = await _loadFeedItems(faculties, additionalFeeds);
      final newItemCount = _calcNewItemCount(feedItems, lastDate);

      emit(NewsFeedLoaded(faculties, additionalFeeds, feedItems, newItemCount));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating news feed date.', error, stacktrace);
      emit(NewsFeedLoadingError());
    }
  }
  */

  Future<List<FeedItem>> _loadFeedItems(
    List<Faculty> faculties,
    List<Feed> additionalFeeds,
  ) async {
    var feedItems = <FeedItem>[];

    // Process faculty feeds
    for (final faculty in faculties) {
      if (faculty.selectedInFeed) {
        for (final feed in faculty.feeds) {
          if (faculty.identifier == 'IM') {
            // Special handling for IM faculty (use webscraping instead of RSS)
            feedItems.addAll(
              await WebscrapingFeedHelper().getNewsList(
                feed.rssUrl,
                faculty.color,
              ),
            );
          } else {
            // Fetch RSS-Feeds
            feedItems.addAll(
              await RssFeedHelpers().getFeed(feed.rssUrl, faculty.color),
            );
          }
        }
      }
    }

    // Process additional RSS-Feeds (general)
    if (additionalFeeds != null) {
      for (final feed in additionalFeeds) {
        if (feed.selected != null && feed.selected) {
          if (feed.type == RssFeedHelpers.typeJSON) {
            // Special handling for JSON feeds (general news)
            feedItems.addAll(
              await JsonFeedHelper().getNewsList(feed.rssUrl, Colors.black),
            );
          } else if (feed.type == RssFeedHelpers.typeWebBoard) {
            feedItems.addAll(
              await WebscrapingFeedHelper()
                  .getNewsList(feed.rssUrl, Colors.black),
            );
          } else if (feed.type == RssFeedHelpers.typeWebCarousel) {
            feedItems.addAll(
              await WebscrapingFeedHelper()
                  .getCarouselList(feed.rssUrl, Colors.black),
            );
          } else {
            feedItems.addAll(
              await RssFeedHelpers().getFeed(feed.rssUrl, Colors.black),
            );
          }
        }
      }
    }

    feedItems = _filterFeedItemsByDate(feedItems);
    unawaited(_newsFeedStore.update(feedItems));
    return feedItems;
  }

  Future<List<Feed>> _getAdditionalSelectedFeeds() async {
    final prefs = await SharedPreferences.getInstance();
    final additionalFeedsStringList = prefs.getStringList('selected_feeds');
    final allAdditionalFeeds = RssFeedHelpers().getAdditionalFeeds();
    final additionalFeeds = <Feed>[];
    if (additionalFeedsStringList != null) {
      for (final feedText in additionalFeedsStringList) {
        for (final feed in allAdditionalFeeds) {
          if (feed.alias == feedText) {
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
    final currentDate = DateTime.now();
    final maxFilterDate =
        DateTime(currentDate.year, currentDate.month + _fliterMonthsFuture);
    final filteredFeedItems = feedItems
        .where((feedItem) => feedItem.date.isBefore(maxFilterDate))
        .toList()
      ..sort((item1, item2) => item2.date.compareTo(item1.date));

    return filteredFeedItems;
  }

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
}
