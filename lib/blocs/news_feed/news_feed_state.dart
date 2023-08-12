import 'package:equatable/equatable.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_result.dart';

abstract class NewsFeedState extends Equatable {
  const NewsFeedState();

  FeedResult get myResult => FeedResult(status: {}, items: []);

  List<Faculty> get myFaculties => [];

  List<Feed> get myAdditionalFeeds => [];

  @override
  List<Object> get props => [];
}

class NewsFeedUninitialized extends NewsFeedState {}

class NewsFeedLoading extends NewsFeedState {}

class NewsFeedLoaded extends NewsFeedState {
  const NewsFeedLoaded(
    this.faculties,
    this.additionalFeeds,
    this.feedResult,
    this.newItemCount,
  );

  // In the future, faculties and additionalFeeds should be replaced
  // by new feed group loading mechanism from the backend
  final List<Faculty> faculties;
  final FeedResult feedResult;
  final List<Feed> additionalFeeds;
  final int newItemCount;

  @override
  FeedResult get myResult => feedResult;

  @override
  List<Faculty> get myFaculties => faculties;

  @override
  List<Feed> get myAdditionalFeeds => additionalFeeds;

  @override
  List<Object> get props => [
        faculties,
        feedResult,
        additionalFeeds,
        newItemCount,
      ];
}

class NewsFeedLoadingError extends NewsFeedState {}
