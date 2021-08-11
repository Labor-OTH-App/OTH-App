import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/rss_feed/faculty_filter_dialog.dart';
import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RssFeedScreen extends StatefulWidget {
  static const routeName = "/rss_feed_screen";

  @override
  _RssFeedScreenState createState() {
    _saveLastVisitedDate();
    return _RssFeedScreenState();
  }

  static Future<void> _updateAdditionalSelectedFeeds(String feedName, bool isDelete) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> selectedFeeds = prefs.getStringList('selected_feeds');
    isDelete ? selectedFeeds.remove(feedName) : selectedFeeds.add(feedName);
    prefs.setStringList('selected_feeds', selectedFeeds);
  }

  static Future<List<String>> _getAdditionalSelectedFeeds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('selected_feeds');
  }

  static Future<void> _saveLastVisitedDate() async {
    int timestamp = DateTime.now().millisecondsSinceEpoch;
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('last_visited_news_feed', timestamp);
  }

  static Future<DateTime> getLastVisitedDate() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('last_visited_news_feed')) {
      int timestamp = prefs.getInt('last_visited_news_feed');
      DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return dateTime;
    } else {
      return DateTime.utc(2000, 1, 1);
    }
  }
}

class _RssFeedScreenState extends State<RssFeedScreen> {
  Completer<void> _refreshCompleter;

  @override
  void initState() {
    super.initState();
    _refreshCompleter = Completer<void>();
  }

  Future _refresh() async {
    BlocProvider.of<NewsFeedBloc>(context).add(UpdateNewsFeed());
    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: new RefreshIndicator(
        color: Theme.of(context).primaryColor,
        child: _feedItemsListView(),
        onRefresh: _refresh,
      ),
    );
  }

  Widget _appBarView() => AppBar(
        title: Text("NEUIGKEITEN"),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: "Liste filtern",
            onPressed: () {
              showDialog(
                  context: context,
                  builder: (BuildContext ctx) {
                    return FacultyFilterDialog();
                  });
            },
          )
        ],
      );

  Widget _feedItemsListView() {
    return BlocConsumer(
      bloc: BlocProvider.of<NewsFeedBloc>(context),
      builder: buildUiOnState,
      listener: buildUiOnState,
    );
  }

  Widget buildUiOnState(BuildContext context, NewsFeedState state) {
    if (state is NewsFeedUninitialized) {
      return _getLoadingContent();
    } else if (state is NewsFeedLoading) {
      return _getLoadingContent();
    } else if (state is NewsFeedLoaded) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getLoadedContent(state.feedItems);
    } else if (state is NewsFeedFailed) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getErrorContent();
    }
    _refreshCompleter.complete();
    _refreshCompleter = Completer();
    return _getErrorContent();
  }

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getErrorContent() {
    return new RefreshIndicator(
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Padding(
            padding: EdgeInsets.fromLTRB(10, 20, 10, 0),
            child: Center(
              child: Text(
                'Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          CircleAvatar(
            radius: 28,
            backgroundColor: Color(int.parse("0xffcfd1d1")),
            child: IconButton(
              icon: Icon(Icons.refresh_outlined, size: 30, color: Colors.black),
              tooltip: 'Refresh',
              onPressed: _refresh,
            ),
          )
        ]),
      ),
      onRefresh: _refresh,
    );
  }

  Widget _getLoadedContent(List<FeedItem> feedItems) {
    return ListView.builder(
      itemCount: feedItems.length,
      itemBuilder: (BuildContext context, int index) =>
          FeedItemWidget(feedItems[index]),
    );
  }
}
