import 'package:flutter/foundation.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';

/// The Status a feed can have
enum FeedResultStatus { success, failure, partial, none }

/// Stateful wrapper for result items
class FeedResult {
  FeedResult({@required this.status, @required this.items}) {
    computeResultStatus();
  }

  final Map<Feed, FeedResultStatus> status;
  final List<FeedItem> items;

  FeedResultStatus _resultStatus;

  FeedResultStatus get resultStatus => _resultStatus;

  /// Calculate the current status based on the individual feed states
  void computeResultStatus() {
    _resultStatus = FeedResultStatus.none;
    final hasSuccess =
        status.values.any((element) => element == FeedResultStatus.success);
    final hasPartial =
        status.values.any((element) => element == FeedResultStatus.partial);
    final hasFailure =
        status.values.any((element) => element == FeedResultStatus.failure);
    if (hasPartial || (hasSuccess && hasFailure)) {
      _resultStatus = FeedResultStatus.partial;
    } else if (hasSuccess) {
      _resultStatus = FeedResultStatus.success;
    } else if (hasFailure) {
      _resultStatus = FeedResultStatus.failure;
    }
  }
}
