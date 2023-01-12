import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/models/webview_screen_arguments.dart';
import 'package:oth_app/screens/webview_screen.dart';

class FeedItemWidget extends StatelessWidget {
  final FeedItem feedItem;
  final double _feedTitleHeight = 62;

  const FeedItemWidget({Key key, this.feedItem}) : super(key: key);

  Future<void> _openFeedItem(BuildContext context) async {
    await Navigator.pushNamed(context, WebviewScreen.routeName,
        arguments:
            WebViewScreenArguments(title: feedItem.title, url: feedItem.link));
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: InkWell(
          onTap: () async {
            await _openFeedItem(context);
          },
          child: Stack(
            children: <Widget>[
              // Card with description/content and date
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Card(
                  child: Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                        child: HtmlWidget(
                          feedItem.description + feedItem.content,
                          hyperlinkColor: Colors.black,
                          onTapUrl: (link) async {
                            {
                              await _openFeedItem(context);
                            }
                          },
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8, bottom: 8),
                          child: Text(
                            DateFormat.yMMMEd('de_DE')
                                .format(feedItem.date)
                                .toString(),
                            textAlign: TextAlign.right,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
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
                  clipper: ShapeBorderClipper(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.only(
                        top: 5.5, left: 4, right: 4, bottom: 4),
                    width: MediaQuery.of(context).size.width,
                    height: _feedTitleHeight,
                    decoration: BoxDecoration(
                        border: Border(
                            left: BorderSide(
                                color: feedItem.color ??
                                    Theme.of(context).primaryColor,
                                width: 5))),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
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
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
