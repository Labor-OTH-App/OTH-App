import 'dart:convert';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/models/news_feed/feed_result.dart';

/// Gets a list of [FeedItem] from an news json endpoint
/// Supports page of news entries
Future<FeedResult> getNewsList(Feed feed, Color color) async {
  final result = <FeedItem>[];

  try {
    // Get news json
    final response = await http.Client().get(Uri.parse(feed.rssUrl));

    if (response.statusCode == 200) {
      // Parse
      final Map json = jsonDecode(response.body);
      // We get a page back, so we need to read the item array
      final List entries = json['items'];
      for (final Map entry in entries) {
        final int epoch = entry['date'];
        final dateTime = DateTime.fromMillisecondsSinceEpoch(epoch * 1000);

          final item = FeedItem(
            title: entry['title'],
            description: entry['description'] ?? '',
            link:
                'https://www.oth-regensburg.de/news/detailansicht/${entry['url']}',
            date: dateTime,
            content: '',
            color: color,
          );

        result.add(item);
      }
    } else {
      throw Exception();
    }
    return FeedResult(
      status: {feed: FeedResultStatus.success},
      items: result,
    );
  } on DioException catch (error, stacktrace) {
    AppLogger.e(
      'Error while fetching news',
      error,
      stacktrace,
    );

    if (error.response.statusCode == 404) {
      return FeedResult(
        status: {feed: FeedResultStatus.failure},
        items: List<FeedItem>.empty(),
      );
    } else {
      return Future.error(error);
    }
  } on Exception catch (error, stacktrace) {
    AppLogger.e(
      'Error while fetching news',
      error,
      stacktrace,
    );
    return Future.error(error);
  }
}
