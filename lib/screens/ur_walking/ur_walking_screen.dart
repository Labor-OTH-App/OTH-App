import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/urwalking_screen_arguments.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/urwalking_screen_arguments.dart';

class UrWalkingScreen extends StatelessWidget {
  const UrWalkingScreen({Key key}) : super(key: key);
  const UrWalkingScreen({Key key}) : super(key: key);

  static const routeName = '/ur-walking-screen';

  UrWalkingScreenArguments _getArguments(BuildContext context) =>
      ModalRoute.of(context).settings.arguments;
  UrWalkingScreenArguments _getArguments(BuildContext context) =>
      ModalRoute.of(context).settings.arguments;

  String _buildUrl(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final arguments = _getArguments(context);
    final buffer = StringBuffer('${APIConfig.urWalkingUrl}?');
  String _buildUrl(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final arguments = _getArguments(context);
    final buffer = StringBuffer('${APIConfig.urWalkingUrl}?');

    if (arguments.start.isNotEmpty) {
      buffer.write('start=${arguments.start}&');
      if (arguments.startLabel.isNotEmpty) {
        buffer.write('startlabel=${arguments.startLabel}&');
    if (arguments.start.isNotEmpty) {
      buffer.write('start=${arguments.start}&');
      if (arguments.startLabel.isNotEmpty) {
        buffer.write('startlabel=${arguments.startLabel}&');
      }
    }

    if (arguments.dest.isNotEmpty) {
      buffer.write('dest=${arguments.dest}&');
      if (arguments.destLabel.isNotEmpty) {
        buffer.write('destlabel=${arguments.destLabel}&');
    if (arguments.dest.isNotEmpty) {
      buffer.write('dest=${arguments.dest}&');
      if (arguments.destLabel.isNotEmpty) {
        buffer.write('destlabel=${arguments.destLabel}&');
      }
    }

    buffer.write('v=ur&lang=${loc.localeName}');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title:
            Text(loc.reorderable_feature_nav_campus_navigation.toUpperCase()),
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(
          url: Uri.parse(
            _buildUrl(context),
          ),
        ),
      ),
    );
  }
}
