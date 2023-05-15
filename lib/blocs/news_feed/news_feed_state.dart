import 'package:equatable/equatable.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';

abstract class NewsFeedState extends Equatable {
  const NewsFeedState();

  @override
  List<Object> get props => [];
}

class NewsFeedUninitialized extends NewsFeedState {}

class NewsFeedLoading extends NewsFeedState {}

class NewsFeedLoaded extends NewsFeedState {
  const NewsFeedLoaded(
    this.faculties,
    this.additionalFeeds,
    this.feedItems,
    this.newItemCount,
  );

  final List<Faculty> faculties;
  final List<FeedItem> feedItems;
  final List<Feed> additionalFeeds;
  final int newItemCount;

  @override
  List<Object> get props => [
        faculties,
        feedItems,
        additionalFeeds,
        newItemCount,
      ];
}

class NewsFeedLoadingError extends NewsFeedState {}
