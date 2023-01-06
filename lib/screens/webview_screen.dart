import 'package:flutter/material.dart';
import 'package:oth_app/models/webview_screen_arguments.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebviewScreen extends StatelessWidget {
  static const routeName = '/feed_item_webview_screen';

  const WebviewScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    WebViewScreenArguments arguments = _getArguments(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(arguments.title),
      ),
      body: WebView(
        initialUrl: arguments.url,
        javascriptMode: JavascriptMode.unrestricted,
      ),
    );
  }

  WebViewScreenArguments _getArguments(BuildContext context) {
    return ModalRoute.of(context).settings.arguments;
  }
}
