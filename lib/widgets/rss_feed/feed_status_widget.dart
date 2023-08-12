import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/helpers/news_feed/general_feed_helper.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_result.dart';

/// Status widget for the newsfeeds.
/// Shows the states of unsuccessfully retrieved feeds
class FeedStatusWidget extends StatefulWidget {
  const FeedStatusWidget({Key key, @required this.feedResult})
      : super(key: key);

  final FeedResult feedResult;

  @override
  State<StatefulWidget> createState() => _FeedStatusState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<FeedResult>('feedResult', feedResult));
  }
}

class _FeedStatusState extends State<FeedStatusWidget> {
  FeedResult _result;
  Map<Feed, FeedResultStatus> _statusMap;
  List<Feed> _feedList;
  AppLocalizations _loc;

  @override
  void initState() {
    super.initState();
    _result = widget.feedResult;
    _statusMap = Map.of(_result.status);
    _statusMap.removeWhere((key, value) => value == FeedResultStatus.success);
    _feedList = List.of(_statusMap.keys);
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return ExpansionTile(
      title: Text(_loc.rss_feed_news_status),
      collapsedBackgroundColor: _getColorFromStatus(_result.resultStatus),
      backgroundColor: _getColorFromStatus(_result.resultStatus),
      children: _feedStatus(),
    );
  }

  /// Generate the status list
  List<Widget> _feedStatus() {
    final result = <Widget>[];
    for (var i = 0; i < _feedList.length; i++) {
      final feed = _feedList[i];
      final tile = ColoredBox(
        color: _getColorFromStatus(_statusMap[feed]),
        child: ListTile(
          title: Text(getLocalizedFeedName(feed.alias, _loc)),
          trailing: Text(_getLocalizedResultStatus(_statusMap[feed])),
        ),
      );
      result.add(tile);
    }

    return result;
  }

  /// Get the color according to the status
  Color _getColorFromStatus(FeedResultStatus status) {
    switch (status) {
      case FeedResultStatus.failure:
        return Colors.red.shade300;
      case FeedResultStatus.partial:
        return Colors.amber.shade300;
      case FeedResultStatus.success:
      case FeedResultStatus.none:
        // Should not be displayed, but handle anyways
        return Colors.cyan.shade100;
    }

    return Colors.transparent;
  }

  /// Get the localized status string
  String _getLocalizedResultStatus(FeedResultStatus status) {
    switch (status) {
      case FeedResultStatus.failure:
        return _loc.rss_feed_status_failure;
        break;
      case FeedResultStatus.partial:
        return _loc.rss_feed_status_partial;
        break;
      case FeedResultStatus.success:
      case FeedResultStatus.none:
      // Should not be displayed
    }
    return status.name;
  }
}
