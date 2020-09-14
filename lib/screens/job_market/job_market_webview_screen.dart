import 'package:flutter/material.dart';
import 'package:flutter_webview_plugin/flutter_webview_plugin.dart';
import 'package:oth_app/models/job_market/job_Item.dart';

class JobItemWebviewScreen extends StatelessWidget {
  static const routeName = "/job_item_webview_screen";

  JobItem _getJobItem(BuildContext context) {
    return ModalRoute.of(context).settings.arguments;
  }

  @override
  Widget build(BuildContext context) {
    JobItem jobItem = _getJobItem(context);

    return WebviewScaffold(
      url: jobItem.url,
      appBar: AppBar(
        title: Text("JOBBESCHREIBUNG"),
      ),
    );
  }
}
