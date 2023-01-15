import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/models/news_feed/feed_item.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/rss_feed/faculty_filter_dialog.dart';
import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RssFeedScreen extends StatefulWidget {
  static const routeName = '/rss_feed_screen';

  const RssFeedScreen({Key key}) : super(key: key);

  @override
  State<RssFeedScreen> createState() => _RssFeedScreenState();

  static Future<DateTime> getLastVisitedDate() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('last_visited_news_feed')) {
      final int timestamp = prefs.getInt('last_visited_news_feed');
      final DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return dateTime;
    } else {
      return DateTime.utc(2000);
    }
  }
}

class _RssFeedScreenState extends State<RssFeedScreen> {
  AppLocalizations _loc;
  Completer<void> _refreshCompleter;

  @override
  void initState() {
    super.initState();
    unawaited(_saveLastVisitedDate());
    _refreshCompleter = Completer<void>();
  }

  Future<void> _refresh() async {
    BlocProvider.of<NewsFeedBloc>(context).add(UpdateNewsFeed());
    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: _appBarView(),
      body: RefreshIndicator(
        color: Theme.of(context).primaryColor,
        onRefresh: _refresh,
        child: _feedItemsListView(),
      ),
    );
  }

  Widget _appBarView() => AppBar(
        title: Text(_loc.rss_feed_title.toUpperCase()),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: _loc.rss_feed_tooltip_filter,
            onPressed: () async => showDialog(
              context: context,
              builder: (ctx) => const FacultyFilterDialog(),
            ),
          )
        ],
      );

  Widget _feedItemsListView() => BlocConsumer(
        bloc: BlocProvider.of<NewsFeedBloc>(context),
        builder: buildUiOnState,
        listener: buildUiOnState,
      );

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

  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  Widget _getErrorContent() => RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
                child: Center(
                  child: Text(
                    _loc.rss_feed_loading_error,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              CircleAvatar(
                radius: 28,
                backgroundColor: Color(int.parse('0xffcfd1d1')),
                child: IconButton(
                  icon: const Icon(
                    Icons.refresh_outlined,
                    size: 30,
                    color: Colors.black,
                  ),
                  tooltip: _loc.rss_feed_tooltip_refresh,
                  onPressed: _refresh,
                ),
              )
            ],
          ),
        ),
      );

  Widget _getLoadedContent(List<FeedItem> feedItems) => ListView.builder(
        itemCount: feedItems.length,
        itemBuilder: (context, index) =>
            FeedItemWidget(feedItem: feedItems[index]),
      );

  static Future<void> _saveLastVisitedDate() async {
    final int timestamp = DateTime.now().millisecondsSinceEpoch;
    final prefs = await SharedPreferences.getInstance();
    unawaited(prefs.setInt('last_visited_news_feed', timestamp));
  }
}
