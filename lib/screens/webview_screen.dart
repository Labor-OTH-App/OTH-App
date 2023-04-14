import 'package:flutter/material.dart';
import 'package:oth_app/models/webview_screen_arguments.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebviewScreen extends StatelessWidget {
  const WebviewScreen({Key key}) : super(key: key);

  static const routeName = '/feed_item_webview_screen';

  WebViewScreenArguments _getArguments(BuildContext context) =>
      ModalRoute.of(context).settings.arguments;

  @override
  Widget build(BuildContext context) {
    final arguments = _getArguments(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(arguments.title),
      ),
      body: WebView(
        initialUrl: arguments.url,
        javascriptMode: JavaScriptMode.unrestricted,
      ),
    );
  }
}
