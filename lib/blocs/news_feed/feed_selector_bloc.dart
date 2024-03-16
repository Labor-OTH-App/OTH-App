import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/news_feed/feed_selector_event.dart';
import 'package:oth_app/blocs/news_feed/feed_selector_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/helpers/news_feed/general_feed_helper.dart'
    as genfeedhelper;
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// BLoC for the Feed Selector (prevents deadlocks if newsfeeds are broken)
class FeedSelectorBloc extends Bloc<FeedSelectorEvent, FeedSelectorState> {
  FeedSelectorBloc() : super(FeedSelectorUninitialized()) {
    _facultyStore = FacultyStore.instance;

    on<FeedSelectorEvent>(_mapFeedSelectorEventToState);
  }

  FacultyStore _facultyStore;

  Future<void> _mapFeedSelectorEventToState(
    FeedSelectorEvent event,
    Emitter<FeedSelectorState> emit,
  ) async {
    if (event is InitFeedSelector) {
      emit(FeedSelectorLoading());
      final faculties = await _facultyStore.getAll();
      final additionalFeeds = await _getAdditionalSelectedFeeds();
      emit(FeedSelectorLoaded(faculties, additionalFeeds));
    }
  }

  /// Get the additional feeds with selection status
  Future<List<Feed>> _getAdditionalSelectedFeeds() async {
    final prefs = await SharedPreferences.getInstance();
    final additionalFeedsStringList = prefs.getStringList('selected_feeds');
    final allAdditionalFeeds = genfeedhelper.getAdditionalFeeds();
    if (additionalFeedsStringList != null) {
      for (final feedText in additionalFeedsStringList) {
        allAdditionalFeeds
            .singleWhereOrNull((element) => element.alias == feedText)
            .selected = true;
      }
    }
    return allAdditionalFeeds;
  }
}
