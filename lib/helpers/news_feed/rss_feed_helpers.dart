import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/models/news_feed/feed_result.dart';
import 'package:xml/xml.dart';

/// Month conversion helper list
const List<String> months = <String>[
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

/// Load the RSS-Feed
Future<FeedResult> getFeed(Feed feed, Color color) async {
  final httpClient = HttpClient();
  final result = <FeedItem>[];

  try {
    final request = await httpClient.getUrl(Uri.parse(feed.rssUrl));
    final response = await request.close();
    if (response.statusCode == HttpStatus.ok) {
      final rawOut = await response.transform(utf8.decoder).join();
      final Iterable xmlOut = XmlDocument.parse(rawOut).findAllElements('item');
      xmlOut.map((node) => parseFeedItem(node, color)).forEach(result.add);
    } else if (response.statusCode == HttpStatus.notFound ||
        response.statusCode == HttpStatus.internalServerError) {
      // Ignore 404 and 500 errors to ensure that
      // other feeds are being loaded and displayed
      return FeedResult(status: {feed: FeedResultStatus.failure}, items: []);
    } else {
      throw Exception(
        'Error getting URL:\nHttp status ${response.statusCode}',
      );
    }
  } on Exception catch (error, stacktrace) {
    AppLogger.e(
      'Error while fetching news',
      error,
      stacktrace,
    );
    return Future.error(error);
  }

  return FeedResult(
    status: {feed: FeedResultStatus.success},
    items: result,
  );
}

/// Parse an RSS XML Element into the internal [FeedItem] representation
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

  return FeedItem(
    title: title,
    description: description,
    link: link,
    date: date,
    content: content,
    color: color,
  );
}
