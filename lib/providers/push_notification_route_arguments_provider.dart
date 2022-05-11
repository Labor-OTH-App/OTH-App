import 'package:oth_app/models/job_market/job_detail_screen_arguments.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/screens/job_market/job_item_detail_screen.dart';
import 'package:oth_app/screens/news_feed/feed_item_webview_screen.dart';

class PushNotificationRouteArgumentsProvider {
  Object getRouteArguments(String route, Map<String, dynamic> data) {
    switch (route) {
      case FeedItemWebviewScreen.routeName:
        return FeedItem.fromJson(data);
      case JobItemDetailScreen.routeName:
        return JobDetailScreenArguments.fromJson(data);
      default:
        return null;
    }
  }
}
