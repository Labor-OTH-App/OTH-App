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

class RssFeedScreen extends StatefulWidget {
  static const routeName = "/rss_feed_screen";

  @override
  _RssFeedScreenState createState() => _RssFeedScreenState();
}

class _RssFeedScreenState extends State<RssFeedScreen> {

  Completer<void> _refreshCompleter;

  @override
  void initState() {
    _refreshCompleter = Completer<void>();

    super.initState();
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

  Widget _feedItemsListView() {
    return BlocBuilder(
      bloc: BlocProvider.of<NewsFeedBloc>(context),
      builder: (BuildContext context, NewsFeedState state) {
        if (state is NewsFeedUninitialized) {
          return _getLoadingContent();
        } else if (state is NewsFeedLoading) {
          return _getLoadingContent();
        } else if (state is NewsFeedLoaded) {
          _refreshCompleter.complete();
          _refreshCompleter = Completer();

          return _getLoadedContent(state.feedItems);
        } else if (state is NewsFeedFailed) {
          return _getErrorContent();
        }

        return _getErrorContent();
      },
    );
  }

  Widget _getLoadingContent() {
    return Center(child: LoadingIndicator(context).get(),);
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text("Ups! Es ist leider ein Fehler aufgetreten.\nProbier's später nochmal.", textAlign: TextAlign.center),
    );
  }

  Widget _getLoadedContent(List<FeedItem> feedItems) {
    return ListView.builder(
      itemCount: feedItems.length,
      itemBuilder: (BuildContext context, int index) => FeedItemWidget(feedItems[index]),
    );
  }
}