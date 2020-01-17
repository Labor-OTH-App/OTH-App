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
      child: ListTile(
        title: Text(
          feedItem.title,
          style: TextStyle(fontSize: 20, color: Colors.black , fontWeight: FontWeight.normal),
        ),
        subtitle: Text(
          feedItem.description + " " + feedItem.date,
          maxLines: 2, // Shows the lines of Text (for each FeedItem)
        ),
        isThreeLine: true,
        onTap: () => _openFeedItem(context),
      ),
      margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
    );
  }
}
