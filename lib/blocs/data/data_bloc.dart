import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/data/data_state.dart';
import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/job_market_store.dart';
import 'package:oth_app/data/news_feed_store.dart';
import 'package:oth_app/helpers/news_feed/rss_feed_helpers.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/repositories/calendar_repository.dart';
import 'package:oth_app/repositories/faculty_repository.dart';
import 'package:oth_app/repositories/job_market_repository.dart';

class DataBloc extends Bloc<DataEvent, DataState> {

  FacultyRepository _facultyRepository;
  CalendarRepository _calendarRepository;
  FacultyStore _facultyStore;
  NewsFeedStore _newsFeedStore;
  CalendarCategoriesStore _eventCategoriesStore;
  JobMarketRepository _jobMarketRepository;
  JobMarketStore _jobMarketStore;

  DataBloc() {
    _facultyRepository = FacultyRepository.instance;
    _calendarRepository = CalendarRepository.instance;
    _facultyStore = FacultyStore.instance;
    _newsFeedStore = NewsFeedStore.instance;
    _eventCategoriesStore = CalendarCategoriesStore.instance;
    _jobMarketRepository = JobMarketRepository.instance;
    _jobMarketStore = JobMarketStore.instance;
  }

  @override
  DataState get initialState => DataUninitialized();

  @override
  Stream<DataState> mapEventToState(DataEvent event) async* {
    if (event is InitData) {
      yield DataLoading();
      try {
        List<Faculty> faculties = await _facultyStore.getAll();
        List<FeedItem> feedItems = await _newsFeedStore.getAll();
        List<EventCategory> eventCategories = await _eventCategoriesStore.getAll();
        List<JobItem> jobItems = await _jobMarketStore.getAll();
        if(faculties.length > 0 || feedItems.length > 0 || eventCategories.length > 0 || jobItems.length > 0)
          yield DataLoaded(faculties, feedItems, eventCategories, jobItems);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
      try {
        List<Faculty> faculties = await _facultyRepository.getAll();
        List<FeedItem> feedItems = await _loadFeedItems(faculties);
        List<EventCategory> eventCategories = await _calendarRepository.getAllCategories();
        List<JobItem> jobItems = await _loadJobItems();
        yield DataLoading();
        yield DataLoaded(faculties, feedItems, eventCategories, jobItems);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    } else if (event is UpdateData) {
      try {
        List<Faculty> faculties = await _facultyStore.getAll();
        List<FeedItem> feedItems = await _loadFeedItems(faculties);
        List<EventCategory> eventCategories = await _eventCategoriesStore.getAll();
        List<JobItem> jobItems = await _loadJobItems();
        yield DataLoading();
        yield DataLoaded(faculties, feedItems, eventCategories, jobItems);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
  }

  Future<List<FeedItem>> _loadFeedItems(List<Faculty> faculties) async {
    List<FeedItem> feedItems = [];
    for(Faculty f in faculties) {
      if(f.selectedInFeed) {
        for (Feed feed in f.feeds) {
          feedItems.addAll(await RssFeedHelpers().getFeed(feed.rssUrl));
        }
      }
    }
    feedItems.sort((item1, item2) => item2.date.compareTo(item1.date));
    _newsFeedStore.update(feedItems);
    return feedItems;
  }

  Future<List<JobItem>> _loadJobItems() async {
    List<JobItem> jobItems = [];

    jobItems.addAll(await _jobMarketRepository.getJobs());

    //jobItems.sort((item1, item2) => item2.date.compareTo(item1.date));
    _jobMarketStore.update(jobItems);
    return jobItems;
  }

}