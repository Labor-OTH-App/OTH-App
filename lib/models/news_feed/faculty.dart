import 'package:oth_app/models/news_feed/feed.dart';

class Faculty {
  String name;
  String identifier;
  List<Feed> feeds;
  bool selectedInFeed;

  Faculty({this.name, this.identifier, this.feeds, this.selectedInFeed});
  Faculty.fromJson(Map<String, dynamic> data) {
    this.name = data["name"];
    this.identifier = data["identifier"];
    this.feeds = data["feeds"].map<Feed>((feed)=>Feed.fromJson(feed)).toList();
    this.selectedInFeed = data["selectedInFeed"] ?? false;
  }

  Map<String, dynamic> toMap() => {
    "name" : name,
    "identifier" : identifier,
    "feeds" : feeds.map((f) => f.toMap()).toList(),
    "selectedInFeed" : selectedInFeed,
  };
}