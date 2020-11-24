import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/screens/news_feed/feed_item_webview_screen.dart';

class FeedItemWidget extends StatelessWidget {
  final FeedItem feedItem;

  FeedItemWidget(this.feedItem);

  void _openFeedItem(BuildContext context) {
    Navigator.pushNamed(context, FeedItemWebviewScreen.routeName,
        arguments: feedItem);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Stack(
        children: <Widget>[
          // Card with description/content and date
          Padding(
            padding: const EdgeInsets.only(top: 50.0),
            child: InkWell(
              onTap: () => _openFeedItem(context),
              child: Card(
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12.0, 16.0, 12.0, 8.0),
                      child: HtmlWidget(
                        feedItem.description + feedItem.content,
                        hyperlinkColor: Colors.black,
                        onTapUrl: (link) async {
                          {
                            _openFeedItem(context);
                          }
                        },
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8.0, bottom: 8.0),
                        child: Text(
                          DateFormat.yMMMEd("de_DE").format(feedItem.date).toString(),
                          textAlign: TextAlign.right,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                              fontWeight: FontWeight.normal),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // show title of feed
          Padding(
            padding: const EdgeInsets.only(top: 5.5),
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: 62,
              child: Card(
                elevation: 5,
                color: feedItem.color != null ? feedItem.color : Theme.of(context).primaryColor,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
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
      ),
    );
  }
}
