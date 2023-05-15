import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:oth_app/models/webview_screen_arguments.dart';

class WebviewScreen extends StatefulWidget {
  const WebviewScreen({Key key}) : super(key: key);

  static const routeName = '/feed_item_webview_screen';

  @override
  State<WebviewScreen> createState() => _WebviewScreenState();
}

class _WebviewScreenState extends State<WebviewScreen> {
  WebViewScreenArguments _getArguments(BuildContext context) =>
      ModalRoute.of(context).settings.arguments;

  final _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted);

  @override
  Widget build(BuildContext context) {
    final arguments = _getArguments(context);
    unawaited(_controller.loadRequest(Uri.parse(arguments.url)));

    return Scaffold(
      appBar: AppBar(
        title: Text(arguments.title),
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(url: Uri.parse(arguments.url)),
      ),
    );
  }
}
