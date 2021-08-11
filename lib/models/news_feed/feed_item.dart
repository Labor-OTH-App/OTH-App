import 'package:flutter/material.dart';

class FeedItem {
  String title;
  String description;
  String link;
  DateTime date;
  String content;
  Color color;

  FeedItem(this.title, this.description, this.link, this.date, this.content,
      this.color);

  FeedItem.fromJson(Map<String, dynamic> data) {
    this.title = data["title"];
    this.description = data["description"];
    this.link = data["link"];
    this.date = DateTime.parse(data["date"]);
    this.content = data["content"];
    this.color = data["color"] != null
        ? Color(int.parse("0xff" + data["color"].toString()))
        : null;
  }

  Map<String, dynamic> toMap() => {
        "title": title,
        "description": description,
        "link": link,
        "date": date.toIso8601String(),
        "content": content,
        "color": color != null
            ? color.toString().substring(10, color.toString().length - 1)
            : null,
      };
}
