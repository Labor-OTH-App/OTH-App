import 'package:equatable/equatable.dart';

abstract class NewsFeedEvent extends Equatable {
  const NewsFeedEvent();

  @override
  List<Object> get props => [];
}

class InitNewsFeed extends NewsFeedEvent {}

class UpdateNewsFeed extends NewsFeedEvent {}

class UpdateDateNewsFeed extends NewsFeedEvent {}

