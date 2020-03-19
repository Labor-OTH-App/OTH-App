import 'package:oth_app/models/feed.dart';

class Faculty {
  String name;
  String identifier;
  List<Feed> feeds;

  Faculty({this.name, this.identifier, this.feeds});
  Faculty.fromJson(Map<String, dynamic> data) {
    this.name = data["name"];
    this.identifier = data["identifier"];
    this.feeds = data["feeds"].map<Feed>((feed)=>Feed.fromJson(feed)).toList();
  }
}