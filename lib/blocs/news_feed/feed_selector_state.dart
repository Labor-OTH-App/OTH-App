import 'package:equatable/equatable.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';

abstract class FeedSelectorState extends Equatable {
  const FeedSelectorState();

  List<Faculty> get myFaculties => [];

  List<Feed> get myAdditionalFeeds => [];

  @override
  List<Object> get props => [];
}

class FeedSelectorUninitialized extends FeedSelectorState {
  @override
  String toString() => 'FeedSelectorUninitialized';
}

class FeedSelectorLoading extends FeedSelectorState {
  @override
  String toString() => 'FeedSelectorLoading';
}

class FeedSelectorLoaded extends FeedSelectorState {
  const FeedSelectorLoaded(
    this.faculties,
    this.additionalFeeds,
  );

  final List<Faculty> faculties;
  final List<Feed> additionalFeeds;

  @override
  List<Faculty> get myFaculties => faculties;

  @override
  List<Feed> get myAdditionalFeeds => additionalFeeds;

  @override
  String toString() => 'FeedSelectorLoaded { Faculties: $faculties, '
      'AdditionalFeeds: $additionalFeeds } ';
}

class FeedSelectorFailed extends FeedSelectorState {
  @override
  String toString() => 'FeedSelectorFailed';
}
