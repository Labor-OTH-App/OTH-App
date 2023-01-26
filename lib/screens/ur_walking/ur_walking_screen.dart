import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// ignore: must_be_immutable
class UrWalkingScreen extends StatelessWidget {
  static const routeName = "/ur-walking-screen";

  UrWalkingScreen(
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

  AppLocalizations loc;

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
    loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.ur_walking_title.toUpperCase()),
      ),
      body: WebView(
        initialUrl: buildUrl(),
        javascriptMode: JavascriptMode.unrestricted,
      ),
    );
  }
}
