import 'package:equatable/equatable.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';

abstract class NewsFeedState extends Equatable {
  NewsFeedState([List props = const []]) : super(props);
}

class NewsFeedUninitialized extends NewsFeedState {
  @override
  String toString() => 'NewsFeedUninitialized';
}

class NewsFeedLoaded extends NewsFeedState {
  final List<Faculty> faculties;
  final List<FeedItem> feedItems;

  var newItemCount = 0;

  NewsFeedLoaded(this.faculties, this.feedItems, lastDate){
    // set new item count
    newItemCount = 0;
    for(var item in feedItems){
      //TODO: clarify if items should have a date in the future and not the upload date!?
      if(item.date.isAfter(lastDate) && !item.date.isAfter(DateTime.now())){
        newItemCount++;
      }
    }
  }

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
