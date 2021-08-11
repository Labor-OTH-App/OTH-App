import 'dart:io';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:xml/xml.dart' as xml;
import 'package:flutter/material.dart';

class RssFeedHelpers {

  static const String RZ_URL = 'https://www.oth-regensburg.de/rechenzentrum/mitteilungen/rss.xml';
  static const String BIB_URL = 'https://www.oth-regensburg.de/hochschule/einrichtungen/hochschulbibliothek/rss-feed-nur-oth-app/rss.xml';
  static const String PRESSE_URL = 'https://www.oth-regensburg.de/presse/rss-feed-nur-oth-app/rss.xml';
  static const String STUDIUM_URL = 'https://www.oth-regensburg.de/studentenverwaltung/rss-feed-nur-oth-app/rss.xml';
  static const String GUT_URL = 'https://www.oth-regensburg.de/hochschule/organisation/verwaltung/abteilung-gebaeude-und-technik/rss-feed-nur-oth-app/rss.xml';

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

  List<Feed> getAdditionalFeeds() {
    List<Feed> feeds = [];
    feeds.add(new Feed(rssUrl: RZ_URL, alias: 'Rechenzentrum'));
    feeds.add(new Feed(rssUrl: BIB_URL, alias: 'Bibliothek'));
    feeds.add(new Feed(rssUrl: PRESSE_URL, alias: 'Presse'));
    feeds.add(new Feed(rssUrl: GUT_URL, alias: 'Gebäude und Technik'));
    feeds.add(new Feed(rssUrl: STUDIUM_URL, alias: 'Abteilung Studium'));
    //feeds['Rechenzentrum'] = RZ_URL;
    //feeds['Bibliothek'] = BIB_URL;
    //feeds['Presse'] = PRESSE_URL;
    //feeds['Gebäude und Technik'] = GUT_URL;
    //feeds['Abteilung Studium'] = STUDIUM_URL;
    return feeds;
  }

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
