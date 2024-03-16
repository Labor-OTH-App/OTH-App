import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/models/news_feed/feed_result.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:oth_app/widgets/rss_feed/faculty_filter_dialog.dart';
import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';
import 'package:oth_app/widgets/rss_feed/feed_status_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RssFeedScreen extends StatefulWidget {
  const RssFeedScreen({Key key}) : super(key: key);

  static const routeName = '/rss_feed_screen';

  /// Get the last visitation date for new items indicator in home screen
  static Future<DateTime> getLastVisitedDate() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('last_visited_news_feed')) {
      final timestamp = prefs.getInt('last_visited_news_feed');
      final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return dateTime;
    } else {
      return DateTime.utc(2000);
    }
  }

  @override
  State<RssFeedScreen> createState() => _RssFeedScreenState();
}

class _RssFeedScreenState extends State<RssFeedScreen> {
  static Future<void> _saveLastVisitedDate() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final prefs = await SharedPreferences.getInstance();
    unawaited(prefs.setInt('last_visited_news_feed', timestamp));
  }

  AppLocalizations _loc;
  Completer<void> _refreshCompleter;

  @override
  void initState() {
    super.initState();
    unawaited(_saveLastVisitedDate());
    _refreshCompleter = Completer<void>();
  }

  /// Refresh the newsfeed
  Future<void> _refresh() async {
    BlocProvider.of<NewsFeedBloc>(context).add(UpdateNewsFeed());
    return _refreshCompleter.future;
  }

  /// Generate the AppBar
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

  /// Bloc listener -> buildUiOnState
  Widget _feedItemsListView() => BlocConsumer(
        bloc: BlocProvider.of<NewsFeedBloc>(context),
        builder: buildUiOnState,
        listener: buildUiOnState,
      );

  /// Handle state changes
  Widget buildUiOnState(BuildContext context, NewsFeedState state) {
    if (state is NewsFeedUninitialized) {
      return _getLoadingContent();
    } else if (state is NewsFeedLoading) {
      return _getLoadingContent();
    } else if (state is NewsFeedLoaded) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getLoadedContent(state.feedResult);
    } else if (state is NewsFeedLoadingError) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getErrorContent();
    }
    _refreshCompleter.complete();
    _refreshCompleter = Completer();
    return _getErrorContent();
  }

  /// Loading Indicator
  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  /// Error text with refresh icon
  Widget _getErrorContent() => _getRefreshableText(_loc.rss_feed_loading_error);

  /// Generalized Text with refresh icon
  Widget _getRefreshableText(String text) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              child: Center(
                child: Text(
                  text,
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
      );

  /// Build the UI from the [FeedResult]
  Widget _getLoadedContent(FeedResult feedResult) => Column(
        children: [
          if (feedResult.resultStatus != FeedResultStatus.success &&
              feedResult.resultStatus != FeedResultStatus.none)
            // Show status if failures occured
            FeedStatusWidget(feedResult: feedResult)
          else
            Container(),
          if (feedResult.items.isEmpty)
            // Show notice if list is empty
            _getRefreshableText(_loc.rss_feed_no_items)
          else
            Expanded(
              child: ListView.builder(
                itemCount: feedResult.items.length,
                itemBuilder: (context, index) =>
                    FeedItemWidget(feedItem: feedResult.items[index]),
              ),
            ),
        ],
      );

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
}
