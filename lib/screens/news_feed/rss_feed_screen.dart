import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/helpers/rss_feed_helpers.dart';
import 'package:oth_app/models/faculty.dart';
import 'package:oth_app/models/feed.dart';
import 'package:oth_app/models/feed_item.dart';
import 'package:oth_app/widgets/rss_feed/faculty_filter_dialog.dart';
import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';

class RssFeedScreen extends StatefulWidget {
  static const routeName = "/rss_feed_screen";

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

  Future<void> _loadFeedItems() async {
    List<Faculty> faculties = await FacultyStore.instance.getAll();
    List<FeedItem> feedItems = [];
    for(Faculty f in faculties) {
      if(f.selectedInFeed) {
        for (Feed feed in f.feeds) {
          feedItems.addAll(await RssFeedHelpers().getFeed(feed.rssUrl));
        }
      }
    }
    feedItems.sort((item1, item2) => item2.date.compareTo(item1.date));
    setState(() {
      _feedItems = feedItems;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: new RefreshIndicator(
        color: Theme.of(context).primaryColor,
        child: _feedItemsListView(),
        onRefresh: _loadFeedItems,
      ),
    );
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
                    return FacultyFilterDialog(onSaved: _loadFeedItems,);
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