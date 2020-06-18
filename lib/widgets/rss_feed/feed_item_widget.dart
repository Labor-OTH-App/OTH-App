import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/screens/news_feed/feed_item_webview_screen.dart';
import 'package:flutter_html/flutter_html.dart';

class FeedItemWidget extends StatelessWidget {
  final FeedItem feedItem;

  FeedItemWidget(this.feedItem);

  void _openFeedItem(BuildContext context) {
    Navigator.pushNamed(context, FeedItemWebviewScreen.routeName,
        arguments: feedItem);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        // Card with description/content and date
        Padding(
          padding: const EdgeInsets.only(top: 50.0, left: 10.0, right: 10.0),
          child: Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  title: Html(
                    data: feedItem.description + feedItem.content,
                    linkStyle: const TextStyle(
                      color: Colors.black,
                    ),
                    onLinkTap: (link) async {
                      {
                        _openFeedItem(context);
                      }
                    },
                  ),
                  subtitle: Text(
                    DateFormat.yMMMEd("de_DE").format(feedItem.date).toString(),
                    textAlign: TextAlign.right,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        fontWeight: FontWeight.normal),
                  ),
                  onTap: () => _openFeedItem(context),
                ),
              ],
            ),
          ),
        ),
        // show title of feed
        Padding(
          padding: const EdgeInsets.only(top: 5.5, left: 10.0, right: 10.0),
          child: Container(
            width: MediaQuery.of(context).size.width,
            height: 62,
            child: Card(
              elevation: 5,
              color: Theme.of(context).primaryColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 7),
                child: InkWell(
                  onTap: () => _openFeedItem(context),
                  child: Text(
                    feedItem.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, letterSpacing: 1.2, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
