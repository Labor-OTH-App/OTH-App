import 'package:equatable/equatable.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';

abstract class NewsFeedState extends Equatable {
  NewsFeedState([List props = const []]) : super(props);

  List<FeedItem> get myItems => [];

  List<Faculty> get myFaculties => [];
}

class NewsFeedUninitialized extends NewsFeedState {
  @override
  String toString() => 'NewsFeedUninitialized';
}

class NewsFeedLoaded extends NewsFeedState {
  final List<Faculty> faculties;
  final List<FeedItem> feedItems;

  final newItemCount;

  NewsFeedLoaded(this.faculties, this.feedItems, this.newItemCount);

  @override
  List<FeedItem> get myItems => this.feedItems;

  @override
  List<Faculty> get myFaculties => this.faculties;

  @override
  String toString() =>
      'NewsFeedLoaded { NewsFeed: ${faculties.toString()}, ${feedItems.toString()}}} ';
}

class NewsFeedLoading extends NewsFeedState {
  @override
  String toString() => 'NewsFeedLoading';
}

class NewsFeedFailed extends NewsFeedState {
  @override
  String toString() => 'NewsFeedFailed';
}
