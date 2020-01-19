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
    String description = xml.findElements('description').single.text;
    String contentEncoded = xml.findElements('content:encoded').single.text;
    String link = xml.findElements('link').single.text;
    String dateRss = xml.findElements('pubDate').single.text;
    String date = dateRss.substring(5, 22);

    String content = contentEncoded;

    content = content.replaceAll("</p>", "");
    content = content.replaceAll("<p>", "");
    content = content.replaceAll("&nbsp;", "");
    content = content.replaceAll("--&gt;", "");
    content = content.replaceAll("href=", "");
    content = content.replaceAll("<a", "");
    content = content.replaceAll("</a>", "");
    content = content.replaceAll("<a>", "");
    content = content.replaceAll("href=", "");
    content = content.replaceAll("&quot;", "");
    content = content.replaceAll("target=", "");
    content = content.replaceAll("_blank", "");
    content = content.replaceAll("<br />", "");
    content = content.replaceAll("<strong>", "");
    content = content.replaceAll("</strong>", "");

    return new FeedItem(title, description, link, date, content);
  }
}
