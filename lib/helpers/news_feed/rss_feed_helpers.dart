import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:xml/xml.dart';

class RssFeedHelpers {
  static const String rzUrl =
      'https://www.oth-regensburg.de/rechenzentrum/mitteilungen/rss.xml';
  static const String bibUrl =
      'https://www.oth-regensburg.de/hochschule/einrichtungen/hochschulbibliothek/rss-feed-nur-oth-app/rss.xml';
  static const String presseUrl =
      'https://www.oth-regensburg.de/presse/rss-feed-nur-oth-app/rss.xml';
  static const String studiumUrl =
      'https://www.oth-regensburg.de/studentenverwaltung/rss-feed-nur-oth-app/rss.xml';
  static const String gutUrl =
      'https://www.oth-regensburg.de/hochschule/organisation/verwaltung/abteilung-gebaeude-und-technik/rss-feed-nur-oth-app/rss.xml';

  List<String> months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];

  List<Feed> getAdditionalFeeds() {
    List<Feed> feeds = [];
    feeds.add(Feed(rssUrl: rzUrl, alias: 'Rechenzentrum'));
    feeds.add(Feed(rssUrl: bibUrl, alias: 'Bibliothek'));
    feeds.add(Feed(rssUrl: presseUrl, alias: 'Presse'));
    feeds.add(Feed(rssUrl: gutUrl, alias: 'Gebäude und Technik'));
    return feeds;
  }

  Future<List<FeedItem>> getFeed(String rssFeedUrl, Color color) async {
    var httpClient = HttpClient();
    List<FeedItem> result = [];
    String error;
    try {
      var request = await httpClient.getUrl(Uri.parse(rssFeedUrl));
      var response = await request.close();
      if (response.statusCode == HttpStatus.ok) {
        String rawOut = await response.transform(utf8.decoder).join();
        Iterable xmlOut = XmlDocument.parse(rawOut).findAllElements('item');
        xmlOut
            .map((node) => parseFeedItem(node, color))
            .forEach((a) => result.add(a));
      } else {
        error = 'Error getting URL:\nHttp status ${response.statusCode}';
      }
    } on Exception catch (exception) {
      error = 'Error getting URL: $exception';
    }

    if (error != null) throw (error);

    return result;
  }

  FeedItem parseFeedItem(XmlElement xml, Color color) {
    String title = xml.findElements('title').single.text;
    String descriptiontext = xml.findElements('description').single.text;

    var contentElements = xml.findElements('content:encoded');
    String content = '';
    if (contentElements.isNotEmpty) {
      content = contentElements.first.text;
    }

    String link = xml.findElements('link').single.text;
    String dateRss = xml.findElements('pubDate').single.text;

    DateFormat dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    String year = dateRss.substring(12, 16);
    String month = (months.indexOf(dateRss.substring(8, 11)) + 1).toString();
    if (month.length == 1) month = '0$month';
    String day = dateRss.substring(5, 7);
    String hour = dateRss.substring(17, 19);
    String minute = dateRss.substring(20, 22);
    String second = dateRss.substring(23, 25);
    DateTime date = dateFormat.parse('$year-$month-$day $hour:$minute:$second');
    String description = '<p>$descriptiontext</p>';

    return FeedItem(title, description, link, date, content, color);
  }
}
