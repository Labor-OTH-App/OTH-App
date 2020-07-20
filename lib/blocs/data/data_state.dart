import 'package:equatable/equatable.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';

abstract class DataState extends Equatable {
  DataState([List props = const []]) : super(props);
}

class DataUninitialized extends DataState {
  @override
  String toString() => 'DataUninitialized';
}

class DataLoaded extends DataState {
  final List<Faculty> faculties;
  final List<FeedItem> feedItems;
  final List<EventCategory> eventCategories;
  final List<JobItem> jobItems;

  DataLoaded(this.faculties, this.feedItems, this.eventCategories, this.jobItems);

  @override
  String toString() =>
      'DataLoaded { Data: ${faculties.toString()}, ${feedItems.toString()}, ${eventCategories.toString()}, ${jobItems.toString()}} ';
}

class DataLoading extends DataState {
  @override
  String toString() => 'DataLoading';
}

class DataFailed extends DataState {
  @override
  String toString() => 'DataFailed';
}
