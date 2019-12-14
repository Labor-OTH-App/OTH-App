import 'package:flutter/material.dart';
import 'package:oth_app/helpers/rss_feed_helpers.dart';
import 'package:oth_app/models/feed_item.dart';
import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/widgets/faculty_selection.dart';

class RssFeedScreen extends StatefulWidget {
  static const routeName = "/rss_feed_screen";

  /*
  final String rssFeedUrl;
  RssFeedScreen({this.rssFeedUrl});
*/

  final String rssFeedUrl =
      "https://www.oth-regensburg.de/fakultaeten/informatik-und-mathematik/schwarzes-brett/rss.xml";

  @override
  _RssFeedScreenState createState() => _RssFeedScreenState();
}

class _RssFeedScreenState extends State<RssFeedScreen> {
  List<FeedItem> _feedItems = [];

  @override
  void initState() {
    _loadFeedItems();

    super.initState();
  }

  void _loadFeedItems() async {
    final items = await RssFeedHelpers().getFeed(widget.rssFeedUrl);
    setState(() {
      _feedItems = items;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: _feedItemsListView(),
    );
  }

  Widget _appBarView() => AppBar(
        title: Text("News-Feed"),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Show Faculties',
            onPressed: () {
              // ToDO
               //FacultySelection();
            },
          ),
        ],
      );

  Widget _feedItemsListView() => ListView.builder(
        itemCount: _feedItems.length,
        itemBuilder: _buildFeedItem,
      );

  Widget _buildFeedItem(BuildContext context, int index) =>
      FeedItemWidget(_feedItems[index]);
}
