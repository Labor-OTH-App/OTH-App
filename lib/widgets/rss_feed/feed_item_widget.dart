import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/screens/news_feed/feed_item_webview_screen.dart';

class FeedItemWidget extends StatelessWidget {
  final FeedItem feedItem;
  final double _feedTitleHeight = 62.0;

  FeedItemWidget(this.feedItem);

  void _openFeedItem(BuildContext context) {
    Navigator.pushNamed(context, FeedItemWebviewScreen.routeName,
        arguments: feedItem);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: InkWell(
        onTap: () => _openFeedItem(context),
        child: Stack(
          children: <Widget>[
            // Card with description/content and date
            Padding(
              padding: const EdgeInsets.only(top: 60.0),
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
                          DateFormat.yMMMEd("de_DE")
                              .format(feedItem.date)
                              .toString(),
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
            // show title of feed
            Card(
              elevation: 5,
              color: Theme.of(context).primaryColor,
              child: ClipPath(
                child: Container(
                  padding: const EdgeInsets.only(
                      top: 5.5, left: 4.0, right: 4.0, bottom: 4.0),
                  width: MediaQuery.of(context).size.width,
                  height: _feedTitleHeight,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      feedItem.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15,
                          letterSpacing: 1.2,
                          color: Colors.white),
                    ),
                  ),
                  decoration: BoxDecoration(
                      border: Border(
                          left: BorderSide(
                              color: (feedItem.color != null
                                  ? feedItem.color
                                  : Theme.of(context).primaryColor),
                              width: 5))),
                ),
                clipper: ShapeBorderClipper(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2))),
              ),
              clipper: ShapeBorderClipper(shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2))),
            ),
          ],
        ),
      ),
    );
  }
}
