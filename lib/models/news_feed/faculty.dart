import 'package:flutter/material.dart';
import 'package:oth_app/models/news_feed/feed.dart';

class Faculty {
  String name;
  String identifier;
  List<Feed> feeds;
  bool selectedInFeed;
  Color color;

  Faculty({this.name, this.identifier, this.feeds, this.selectedInFeed, this.color});
  Faculty.fromJson(Map<String, dynamic> data) {
    this.name = data["name"];
    this.identifier = data["identifier"];
    this.feeds = data["feeds"].map<Feed>((feed)=>Feed.fromJson(feed)).toList();
    this.selectedInFeed = data["selectedInFeed"] ?? false;
    this.color = data["color"] != null ? Color(int.parse("0xff" + data["color"].toString())) : null;
  }

  Map<String, dynamic> toMap() => {
    "name" : name,
    "identifier" : identifier,
    "feeds" : feeds.map((f) => f.toMap()).toList(),
    "selectedInFeed" : selectedInFeed,
    "color" : color != null ? color.toString().substring(10, color.toString().length - 1) : null,
  };
}