import 'package:flutter/material.dart';
import 'package:flutter_webview_plugin/flutter_webview_plugin.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';

class FeedItemWebviewScreen extends StatelessWidget {
  static const routeName = "/feed_item_webview_screen";

  const FeedItemWebviewScreen({Key key}) : super(key: key);

  FeedItem _getFeedItem(BuildContext context) {
    return ModalRoute.of(context).settings.arguments;
  }

  @override
  Widget build(BuildContext context) {
    FeedItem feedItem = _getFeedItem(context);

    return WebviewScaffold(
      url: feedItem.link,
      appBar: AppBar(
        title: Text(feedItem.title),
      ),
    );
  }
}
