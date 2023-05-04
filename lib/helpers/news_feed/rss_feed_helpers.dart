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

  List<String> months = <String>[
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

  List<Feed> getAdditionalFeeds() => <Feed>[
        Feed(rssUrl: rzUrl, alias: 'Rechenzentrum'),
        Feed(rssUrl: bibUrl, alias: 'Bibliothek'),
        Feed(rssUrl: presseUrl, alias: 'Presse'),
        Feed(rssUrl: gutUrl, alias: 'Gebäude und Technik')
      ];

  Future<List<FeedItem>> getFeed(String rssFeedUrl, Color color) async {
    final httpClient = HttpClient();
    final result = <FeedItem>[];

    final request = await httpClient.getUrl(Uri.parse(rssFeedUrl));
    final response = await request.close();
    if (response.statusCode == HttpStatus.ok) {
      final rawOut = await response.transform(utf8.decoder).join();
      final Iterable xmlOut = XmlDocument.parse(rawOut).findAllElements('item');
      xmlOut.map((node) => parseFeedItem(node, color)).forEach(result.add);
    } else if (response.statusCode == HttpStatus.notFound ||
        response.statusCode == HttpStatus.internalServerError) {
      // Ignore 404 and 500 errors to ensure that
      // other feeds are being loaded and displayed
    } else {
      throw Exception(
        'Error getting URL:\nHttp status ${response.statusCode}',
      );
    }

    return result;
  }

  FeedItem parseFeedItem(XmlElement xml, Color color) {
    final title = xml.findElements('title').single.text;
    final descriptiontext = xml.findElements('description').single.text;

    final contentElements = xml.findElements('content:encoded');
    var content = '';
    if (contentElements.isNotEmpty) {
      content = contentElements.first.text;
    }

    final link = xml.findElements('link').single.text;
    final dateRss = xml.findElements('pubDate').single.text;

    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    final year = dateRss.substring(12, 16);
    var month = (months.indexOf(dateRss.substring(8, 11)) + 1).toString();
    if (month.length == 1) {
      month = '0$month';
    }
    final day = dateRss.substring(5, 7);
    final hour = dateRss.substring(17, 19);
    final minute = dateRss.substring(20, 22);
    final second = dateRss.substring(23, 25);
    final date = dateFormat.parse('$year-$month-$day $hour:$minute:$second');
    final description = '<p>$descriptiontext</p>';

    return FeedItem(title, description, link, date, content, color);
  }
}
