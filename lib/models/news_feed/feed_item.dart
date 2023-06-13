import 'package:flutter/material.dart';

class FeedItem {
  FeedItem({
    this.title,
    this.description,
    this.link,
    this.date,
    this.content,
    this.color,
  });

  factory FeedItem.fromJson(Map<String, dynamic> data) => FeedItem(
        title: data['title'],
        description: data['description'],
        link: data['link'],
        date: data['date'] = null ? DateTime.parse(data['date']) : null,
        content: data['content'],
        color: data['color'] != null
            ? Color(int.parse('0xff${data['color']}'))
            : null,
      );

  final String title;
  final String description;
  final String link;
  final DateTime date;
  final String content;
  final Color color;

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'link': link,
        'date': date.toIso8601String(),
        'content': content,
        'color': color?.toString()?.substring(10, color.toString().length - 1),
      };
}
