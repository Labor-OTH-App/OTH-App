import 'dart:io';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:xml/xml.dart' as xml;
import 'package:flutter/material.dart';

class RssFeedHelpers {
  List<String> months = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"
  ];

  Future<List<FeedItem>> getFeed(String rssFeedUrl, Color color) async {
    var httpClient = new HttpClient();
    List<FeedItem> result = [];
    String error;
    try {
      var request = await httpClient.getUrl(Uri.parse(rssFeedUrl));
      var response = await request.close();
      if (response.statusCode == HttpStatus.ok) {
        String rawOut = await response.transform(utf8.decoder).join();
        Iterable xmlOut = xml.parse(rawOut).findAllElements('item');
        xmlOut
            .map((node) => parseFeedItem(node, color))
            .forEach((a) => result.add(a));
      } else {
        error = 'Error getting URL:\nHttp status ${response.statusCode}';
      }
    } catch (exception) {
      error = "Error getting URL: $exception";
    }

    if (error != null) throw (error);

    return result;
  }

  FeedItem parseFeedItem(xml.XmlElement xml, Color color) {
    String title = xml.findElements('title').single.text;
    String descriptiontext = xml.findElements('description').single.text;

    var contentElements = xml.findElements('content:encoded');
    String content = "";
    if (contentElements.isNotEmpty) {
      content = contentElements.first.text;
    }

    String link = xml.findElements('link').single.text;
    String dateRss = xml.findElements('pubDate').single.text;

    DateFormat dateFormat = DateFormat("yyyy-MM-dd HH:mm:ss");
    String year = dateRss.substring(12, 16);
    String month = (months.indexOf(dateRss.substring(8, 11)) + 1).toString();
    if (month.length == 1) month = "0" + month;
    String day = dateRss.substring(5, 7);
    String hour = dateRss.substring(17, 19);
    String minute = dateRss.substring(20, 22);
    String second = dateRss.substring(23, 25);
    DateTime date = dateFormat.parse("$year-$month-$day $hour:$minute:$second");
    String description = "<p>" + descriptiontext + "</p>";

    return new FeedItem(title, description, link, date, content, color);
  }
}
