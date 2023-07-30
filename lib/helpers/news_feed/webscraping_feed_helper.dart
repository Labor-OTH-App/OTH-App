import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:oth_app/helpers/news_feed/general_feed_helper.dart'
    as genfeedhelper;
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/models/news_feed/feed_result.dart';

const String _boardClass = 'more';
const String _carouselClass = 'c-teaserbox__link';

/// Returns the web feed type or empty string if not supported
String determineFeedType(http.Response response) {
  final document = parse(response.body);

  if (_findElementAnchorsByClass(document, _boardClass).isNotEmpty) {
    return genfeedhelper.typeWebBoard;
  } else if (_findElementAnchorsByClass(document, _carouselClass).isNotEmpty) {
    return genfeedhelper.typeWebCarousel;
  }

  return '';
}

/// Gets a list of [FeedItem] from an article news list
/// Used for Schwarzes Brett news
Future<FeedResult> getNewsList(Feed feed, Color color) async {
  return _fetchLinksFromHtml(feed, color, _boardClass);
}

/// Gets a list of [FeedItem] from an article news carousel
/// Used for library news
Future<FeedResult> getCarouselList(Feed feed, Color color) async {
  return _fetchLinksFromHtml(feed, color, _carouselClass);
}

/// Gets a list of [FeedItem] from an article news container.
/// The URL should contain <a> elements of linkElementClass
Future<FeedResult> _fetchLinksFromHtml(
  Feed feed,
  Color color,
  String linkElementClass,
) async {
  final result = <FeedItem>[];
  var hasFailure = false;

  try {
    // Dont work with _baseService,
    // because here is coming an HTML Website back
    final response = await http.Client().get(Uri.parse(feed.rssUrl));

    if (response.statusCode == 200) {
      // Parsing Schwarzes Brett website
      final document = parse(response.body);

      // Get all links to the sub-entries
      final resultTables =
          _findElementAnchorsByClass(document, linkElementClass);

      // Perform detail page webscraping for all sub-entries
      for (final element in resultTables) {
        var link = element.attributes['href'];
        // Handle relative paths
        if (!link.startsWith('http')) {
          link = Uri.parse(feed.rssUrl).origin + link;
        }

        // Try to scrape detail page; Add only if successful
        final parsedItem = await parseDetailPage(link, color);
        if (parsedItem != null) {
          result.add(parsedItem);
        } else {
          hasFailure = true;
        }
      }
    } else {
      throw Exception();
    }
    var status = FeedResultStatus.success;
    if (hasFailure && result.isEmpty) {
      status = FeedResultStatus.failure;
    } else if (hasFailure) {
      status = FeedResultStatus.partial;
    }
    return FeedResult(
      status: {feed: status},
      items: result,
    );
  } on DioException catch (error, stacktrace) {
    AppLogger.e(
      'Error while fetching news from ${feed.rssUrl}\n'
      'with class $linkElementClass',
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
      'Error while fetching news from ${feed.rssUrl}\n'
      'with class $linkElementClass',
      error,
      stacktrace,
    );
    return Future.error(error);
  }
}

/// Finds a list of anchor elements with the specified class in the document
List<dom.Element> _findElementAnchorsByClass(
  dom.Document document,
  String linkElementClass,
) {
  return document
      .getElementsByClassName(linkElementClass)
      .where(
        (element) => element.localName == 'a',
      )
      .toList();
}

/// Parses an article detail page into [FeedItem]
/// detailPage takes a URL of the detail page
Future<FeedItem> parseDetailPage(String detailPage, Color color) async {
  try {
    // Dont work with _baseService,
    // because here is coming an HTML Website back
    final response = await http.Client().get(Uri.parse(detailPage));

    if (response.statusCode == 200) {
      // Parsing detail page of news items
      final document = parse(response.body);

      // Get title element (h1 html element)
      final title = document.getElementsByTagName('h1').firstWhereOrNull(
            (element) => element.attributes['itemprop'] == 'headline',
          );
      if (title == null) {
        return null;
      }

      // Get date element (time html element)
      final date = document.getElementsByTagName('time').firstWhereOrNull(
            (element) => element.attributes['itemprop'] == 'datePublished',
          );

      // Get description text (only the first paragraph in the box)
      final description =
          document.getElementsByTagName('span').firstWhereOrNull(
                (element) => element.attributes['itemprop'] == 'description',
              );

      // Parse date string
      final dateFormat = DateFormat('dd.MM.yyyy');
      final dateTime =
          dateFormat.parse(date.text.replaceAll('\n', '').replaceAll('\t', ''));

      // Create feed item (internal structure)
      return FeedItem(
        title:title.text,
        description:description?.text ?? '',
        link:detailPage,
        date:dateTime,
        content:'',
        color: color,
      );
    } else {
      throw Exception();
    }
  } on DioException catch (error, stacktrace) {
    AppLogger.e(
      'Error while fetching detail page ($detailPage).',
      error,
      stacktrace,
    );

    if (error.response.statusCode == 404) {
      return null;
    } else {
      return Future.error(error);
    }
  } on Exception catch (error, stacktrace) {
    AppLogger.e(
      'Error while fetching detail page ($detailPage).',
      error,
      stacktrace,
    );
    return Future.error(error);
  }
}
