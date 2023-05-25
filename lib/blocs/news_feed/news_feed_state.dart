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
    this._faculties,
    this._additionalFeeds,
    this._feedItems,
    this._newItemCount,
  );

  final List<Faculty> _faculties;
  final List<FeedItem> _feedItems;
  final List<Feed> _additionalFeeds;
  final int _newItemCount;

  List<Faculty> get faculties => _faculties;

  List<FeedItem> get feedItems => _feedItems;

  List<Feed> get additionalFeeds => _additionalFeeds;

  int get newItemCount => _newItemCount;
}

class NewsFeedLoadingError extends NewsFeedState {}
