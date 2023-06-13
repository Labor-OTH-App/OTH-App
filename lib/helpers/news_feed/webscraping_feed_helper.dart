import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';

class WebscrapingFeedHelper {
  /// Gets a list of [FeedItem] from an article news list
  /// Used for Schwarzes Brett news
  Future<List<FeedItem>> getNewsList(String url, Color color) async {
    return _fetchLinksFromHtml(url, color, 'more');
  }

  /// Gets a list of [FeedItem] from an article news carousel
  /// Used for library news
  Future<List<FeedItem>> getCarouselList(String url, Color color) async {
    return _fetchLinksFromHtml(url, color, 'c-teaserbox__link');
  }

  /// Gets a list of [FeedItem] from an article news container.
  /// The URL should contain <a> elements of linkElementClass
  Future<List<FeedItem>> _fetchLinksFromHtml(
    String url,
    Color color,
    String linkElementClass,
  ) async {
    final result = <FeedItem>[];

    try {
      // Dont work with _baseService,
      // because here is coming an HTML Website back
      final response = await http.Client().get(Uri.parse(url));

      if (response.statusCode == 200) {
        // Parsing Schwarzes Brett website
        final document = parse(response.body);

        // Get all links to the sub-entries
        final resultTables = document
            .getElementsByClassName(linkElementClass)
            .where((element) => element.localName == 'a')
            .toList();

        // Perform detail page webscraping for all sub-entries
        for (final element in resultTables) {
          var link = element.attributes['href'];
          // Handle relative paths
          if (!link.startsWith('http')) {
            link = Uri.parse(url).origin + link;
          }

          // Try to scrape detail page; Add only if successful
          final parsedItem = await parseDetailPage(link, color);
          if (parsedItem != null) {
            result.add(parsedItem);
          }
        }
      } else {
        throw Exception();
      }
      return result;
    } on DioException catch (error, stacktrace) {
      AppLogger.e(
        'Error while fetching news from $url\nwith class $linkElementClass',
        error,
        stacktrace,
      );

      if (error.response.statusCode == 404) {
        return List<FeedItem>.empty();
      } else {
        return Future.error(error);
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while fetching news from $url\nwith class $linkElementClass',
        error,
        stacktrace,
      );
      return Future.error(error);
    }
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
        final dateTime = dateFormat
            .parse(date.text.replaceAll('\n', '').replaceAll('\t', ''));

        // Create feed item (internal structure)
        return FeedItem(
          title: title.text,
          description: description?.text ?? '',
          link: detailPage,
          date: dateTime,
          content: '',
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
}
