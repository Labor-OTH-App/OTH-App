import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:oth_app/helpers/urwalking_helper.dart';
import 'package:oth_app/models/urwalking_screen_arguments.dart';

class UrWalkingScreen extends StatelessWidget {
  const UrWalkingScreen({Key key}) : super(key: key);

  static const routeName = '/ur-walking-screen';

  UrWalkingScreenArguments _getArguments(BuildContext context) =>
      ModalRoute.of(context).settings.arguments;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final arguments = _getArguments(context);

    return Scaffold(
      appBar: AppBar(
        title:
            Text(loc.reorderable_feature_nav_campus_navigation.toUpperCase()),
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(
          url: Uri.parse(
            buildUrWalkingUrl(loc, arguments),
          ),
        ),
      ),
    );
  }
}
