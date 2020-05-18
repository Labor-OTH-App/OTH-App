import 'dart:io';
import 'dart:convert';
import 'package:oth_app/models/feed_item.dart';
import 'package:xml/xml.dart' as xml;

class RssFeedHelpers {
  Future<List<FeedItem>> getFeed(String rssFeedUrl) async {
    var httpClient = new HttpClient();
    List<FeedItem> result = [];
    String error;
    try {
      var request = await httpClient.getUrl(Uri.parse(rssFeedUrl));
      var response = await request.close();
      if (response.statusCode == HttpStatus.ok) {
        String rawOut = await response.transform(utf8.decoder).join();
        Iterable xmlOut = xml.parse(rawOut).findAllElements('item');
        xmlOut.map((node) => parseFeedItem(node)).forEach((a) => result.add(a));
      } else {
        error = 'Error getting URL:\nHttp status ${response.statusCode}';
      }
    } catch (exception) {
      error = "Error getting URL: $exception";
    }

    if (error != null) throw (error);

    return result;
  }

  FeedItem parseFeedItem(xml.XmlElement xml) {
    String title = xml.findElements('title').single.text;
    String descriptiontext = xml.findElements('description').single.text;

    var contentElements = xml.findElements('content:encoded');
    String content = "";
    if (contentElements.isNotEmpty) {
      content = contentElements.first.text;
    }

    String link = xml.findElements('link').single.text;
    String dateRss = xml.findElements('pubDate').single.text;

    String date = dateRss.substring(5, 22);
    String description = "<p>" + descriptiontext + "</p>";


    return new FeedItem(title, description, link, date, content);
  }
}
