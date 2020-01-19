import 'package:flutter/material.dart';
import 'package:oth_app/models/feed_item.dart';
import 'package:oth_app/screens/feed_item_webview_screen.dart';

class FeedItemWidget extends StatelessWidget {
  final FeedItem feedItem;

  FeedItemWidget(this.feedItem);

  void _openFeedItem(BuildContext context) {
    Navigator.pushNamed(context, FeedItemWebview.routeName,
        arguments: feedItem);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black,
      child: Column(
        children: <Widget>[
          ListTile(
            title: Text(
              feedItem.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.normal),
            ),
            //isThreeLine: false,
            onTap: () => _openFeedItem(context),
          ),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  title: Text(
                    feedItem.description + feedItem.content,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.black,
                        fontWeight: FontWeight.normal),
                  ),
                  subtitle: Text(
                    feedItem.date,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                  onTap: () => _openFeedItem(context),
                ),
              ],
            ),
          ),
        ],
      ),
      margin: EdgeInsets.only(top: 15.0, right: 10.0, left: 10.0),
    );
  }
}
