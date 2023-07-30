import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:oth_app/helpers/news_feed/json_feed_helper.dart'
    as jsonfeedhelper;
import 'package:oth_app/helpers/news_feed/rss_feed_helpers.dart'
    as rssfeedhelper;
import 'package:oth_app/helpers/news_feed/webscraping_feed_helper.dart'
    as wsfeedhelper;
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/models/news_feed/feed_result.dart';
import 'package:xml/xml.dart';

const String typeJSON = 'JSON';
const String typeRSS = 'RSS';
const String typeWebCarousel = 'WEB-CAROUSEL';
const String typeWebBoard = 'WEB-BOARD';

const List<String> feedTypes = [
  typeJSON,
  typeRSS,
  typeWebCarousel,
  typeWebBoard,
];

const String generalNewsUrl =
    'https://www.oth-regensburg.de/api/news.json?tx_othsolr_solrapi%5BadditionalFilters%5D%5B%5D=pid%3A%281062%29';

const String libraryNewsUrl = 'https://bibliothek.oth-regensburg.de/';
const String internationalStudentNewsUrl =
    'https://im-vm-103-production.hs-regensburg.de/v1/newsfeed/10/feedItems';

/// Main entry point for additional feeds.
/// Supported types: RSS, JSON, WEB-BOARD, WEB-CAROUSEL
List<Feed> getAdditionalFeeds() => <Feed>[
      Feed(rssUrl: generalNewsUrl, type: typeJSON, alias: 'NEWS'),
      Feed(rssUrl: libraryNewsUrl, type: typeWebCarousel, alias: 'BIB'),
      Feed(rssUrl: internationalStudentNewsUrl, type: typeRSS, alias: 'INT'),
    ];

/// Determines the feed type (RSS, JSON, WEB-BOARD, WEB-CAROUSEL) based on the
/// document contents
Future<String> determineFeedType(Feed feed) async {
  try {
    // fetch the document
    final response = await http.Client().get(Uri.parse(feed.rssUrl));
    if (response.statusCode == HttpStatus.ok) {
      // try to parse as RSS item
      try {
        final xmlOut = XmlDocument.parse(response.body);

        // Check if document contains rss or html tag
        if (xmlOut.rootElement.localName == 'rss') {
          return typeRSS;
        } else if (xmlOut.rootElement.localName == 'html') {
          return wsfeedhelper.determineFeedType(response);
        }
      } on XmlException {
        // Not an xml document; continue
      }

      // Malformed XML --> Check if HTML can be parsed
      final parser = html.HtmlParser(response.body)..parse();

      // Check for rss start
      if (parser.errors
          .where(
            (element) =>
                element.errorCode ==
                    'expected-tag-name-but-got-question-mark' ||
                element.message.contains('Unexpected start tag (rss)'),
          )
          .isEmpty) {
        return wsfeedhelper.determineFeedType(response);
      }

      // try to parse as JSON item
      try {
        jsonDecode(response.body);
        return typeJSON;
      } on FormatException {
        // Not valid json; continue
      }
    }

    // Feed not of any supported type
    return '';
  } on Exception catch (error, stacktrace) {
    AppLogger.e(
      'Error while deciding feed type',
      error,
      stacktrace,
    );
    return Future.error(error);
  }
}

/// Get the localized feed name based on alias if available
String getLocalizedFeedName(String alias, AppLocalizations loc) {
  switch (alias) {
    case 'AL':
      return loc.faculty_civil_alumni;
    case 'ANK':
      return loc.faculty_applied_natural_sciences_and_cultural_studies;
    case 'ARC':
      return loc.faculty_architecture;
    case 'ASG':
      return loc.faculty_civil_social_and_health_care;
    case 'BAU':
      return loc.faculty_civil_engineering;
    case 'BW':
      return loc.faculty_civil_business_studies;
    case 'EI':
      return loc.faculty_civil_electrical_engineering;
    case 'IM':
      return loc.faculty_civil_computer_science;
    case 'MB':
      return loc.faculty_civil_mechanical_engineering;
    case 'NEWS':
      return loc.rss_feed_general_news;
    case 'BIB':
      return loc.rss_feed_library_news;
    case 'INT':
      return loc.rss_feed_international_students_news;
    default:
      return alias;
  }
}

/// Gets the [FeedItem]s encased in [FeedResult] from
/// the feed based on the saved feed type
Future<FeedResult> getFeed(Feed feed, Color color) async {
  if (feed.type == '') {
    feed.type = await determineFeedType(feed);
  }
  try {
    if (feed.type == typeJSON) {
      return jsonfeedhelper.getNewsList(feed, color);
    } else if (feed.type == typeWebBoard) {
      return wsfeedhelper.getNewsList(feed, color);
    } else if (feed.type == typeWebCarousel) {
      return wsfeedhelper.getCarouselList(feed, color);
    } else if (feed.type == typeRSS) {
      return rssfeedhelper.getFeed(feed, color);
    }
  } on Exception catch (error, stacktrace) {
    AppLogger.e('Error while loading newsfeed $feed', error, stacktrace);
  }

  return Future.value(
    FeedResult(
      status: {feed: FeedResultStatus.failure},
      items: List<FeedItem>.empty(),
    ),
  );
}
