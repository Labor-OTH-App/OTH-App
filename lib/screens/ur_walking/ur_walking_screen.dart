import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:webview_flutter/webview_flutter.dart';

class UrWalkingScreen extends StatefulWidget {
  const UrWalkingScreen({
    Key key,
    this.start = '%5B58,1,othseybothstr%5D',
    this.startLabel = 'Infopoint%20(OTH%20Seybothstr.%20EG)',
    this.dest,
    this.destLabel,
  }) : super(key: key);

  static const routeName = '/ur-walking-screen';

  final String start;
  final String startLabel;
  final String dest;
  final String destLabel;

  @override
  State<UrWalkingScreen> createState() => _UrWalkingScreenState();
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('start', start))
      ..add(StringProperty('startLabel', startLabel))
      ..add(StringProperty('dest', dest))
      ..add(StringProperty('destLabel', destLabel));
  }
}

class _UrWalkingScreenState extends State<UrWalkingScreen> {
  String buildUrl() {
    final buffer = StringBuffer('https://urwalking.ur.de/navi/?');

    if (widget.start != null) {
      buffer.write('start=${widget.start}&');
      if (widget.startLabel != null) {
        buffer.write('startlabel=${widget.startLabel}&');
      }
    }

    if (widget.dest != null) {
      buffer.write('dest=${widget.dest}&');
      if (widget.destLabel != null) {
        buffer.write('destlabel=${widget.destLabel}&');
      }
    }

    buffer.write('v=ur');
    return buffer.toString();
  }

  WebViewController controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    unawaited(controller.loadRequest(Uri.parse(buildUrl())));

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.ur_walking_title.toUpperCase()),
      ),
      body: WebViewWidget(
        controller: controller,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('destLabel', widget.destLabel))
      ..add(StringProperty('dest', widget.dest))
      ..add(StringProperty('startLabel', widget.startLabel))
      ..add(StringProperty('start', widget.start))
      ..add(DiagnosticsProperty<WebViewController>('controller', controller));
  }
}
