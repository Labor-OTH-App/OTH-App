import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/rss_feed_helpers.dart';
import 'package:oth_app/models/faculty.dart';
import 'package:oth_app/models/feed_item.dart';
import 'package:oth_app/services/faculty_service.dart';
import 'package:oth_app/widgets/rss_feed/faculty_filter_dialog.dart';
import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';

class RssFeedScreen extends StatefulWidget {
  static const routeName = "/rss_feed_screen";

  @override
  _RssFeedScreenState createState() => _RssFeedScreenState();
}

class _RssFeedScreenState extends State<RssFeedScreen> {
  Config config;
  List<FeedItem> _feedItems = [];

  @override
  void initState() {
    config = Provider.of<Config>(context, listen: false);
    _loadFeedItems();
    super.initState();
  }

  void _loadFeedItems() async {
    String facultyRssUrl =
        await _getCurrentFacultyFeedUrl(config.getSelectedFaculty());
    final items = await RssFeedHelpers().getFeed(facultyRssUrl);
    //request data for faculty (with dio)
    setState(() {
      _feedItems = items;
    });
  }

  Future<String> _getCurrentFacultyFeedUrl(String facultyId) async {
    Faculty faculty = await FacultyService().getFacultyById(facultyId);
    if (faculty.feeds.length == 0) return "";

    return faculty.feeds[0].rssUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: new RefreshIndicator(
        child: _feedItemsListView(),
        onRefresh: _onRefresh,
      ),
    );
  }

  Future<Null> _onRefresh() {
    Completer<Null> completer = new Completer<Null>();
    Timer timer = new Timer(new Duration(seconds: 1), () {
      completer.complete();
    });
    return completer.future;
  }

  Widget _appBarView() => AppBar(
        title: Text("News-Feed"),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              showDialog(
                  context: context,
                  builder: (BuildContext ctx) {
                    return FacultyFilterDialog();
                  }
              );
            },
          )
        ],
      );

  Widget _feedItemsListView() => ListView.builder(
        itemCount: _feedItems.length,
        itemBuilder: _buildFeedItem,
      );

  Widget _buildFeedItem(BuildContext context, int index) =>
      FeedItemWidget(_feedItems[index]);
}