import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class UrWalkingScreen extends StatelessWidget {
  static const routeName = "/ur-walking-screen";

  const UrWalkingScreen(
      {Key key,
      this.start = '%5B58,1,othseybothstr%5D',
      this.startLabel = 'Infopoint%20(OTH%20Seybothstr.%20EG)',
      this.dest,
      this.destLabel})
      : super(key: key);
  final String start;
  final String startLabel;
  final String dest;
  final String destLabel;

  String buildUrl() {
    StringBuffer buffer = StringBuffer('https://urwalking.ur.de/navi/?');

    if (start != null) {
      buffer.write('start=$start&');
      if (startLabel != null) {
        buffer.write('startlabel=$startLabel&');
      }
    }

    if (dest != null) {
      buffer.write('dest=$dest&');
      if (destLabel != null) {
        buffer.write('destlabel=$destLabel&');
      }
    }

    buffer.write('v=ur');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Navigation'),
      ),
      body: WebView(
        initialUrl: buildUrl(),
        javascriptMode: JavascriptMode.unrestricted,
      ),
    );
  }
}
