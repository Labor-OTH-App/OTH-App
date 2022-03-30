import 'package:flutter/material.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:webview_flutter/webview_flutter.dart';

class FeedItemWebviewScreen extends StatelessWidget {
  static const routeName = "/feed_item_webview_screen";

  const FeedItemWebviewScreen({Key key}) : super(key: key);

  FeedItem _getFeedItem(BuildContext context) {
    return ModalRoute.of(context).settings.arguments;
  }

  @override
  Widget build(BuildContext context) {
    FeedItem feedItem = _getFeedItem(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(feedItem.title),
      ),
      body: WebView(
        initialUrl: feedItem.link,
        javascriptMode: JavascriptMode.unrestricted,
      ),
    );
  }
}
