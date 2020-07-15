import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_state.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
//import 'package:oth_app/widgets/rss_feed/faculty_filter_dialog.dart';
//import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';

class RoomFinderOverviewScreen extends StatefulWidget {
  static const routeName = "/roomfinder_overview_screen";

  @override
  _RoomFinderOverviewScreenState createState() => _RoomFinderOverviewScreenState();
}

class _RoomFinderOverviewScreenState extends State<RoomFinderOverviewScreen> {

  Completer<void> _refreshCompleter;

  @override
  void initState() {
    _refreshCompleter = Completer<void>();

    super.initState();
  }

  Future _refresh() async {
    BlocProvider.of<DataBloc>(context).add(UpdateData());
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

  Widget _feedItemsListView() {
    return BlocBuilder(
      bloc: BlocProvider.of<DataBloc>(context),
      builder: (BuildContext context, DataState state) {
        if (state is DataUninitialized) {
          return _getLoadingContent();
        } else if (state is DataLoading) {
          return _getLoadingContent();
        } else if (state is DataLoaded) {
          _refreshCompleter.complete();
          _refreshCompleter = Completer();

          return _getLoadedContent(state.feedItems);
        } else if (state is DataFailed) {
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
      child: Text("Ups! Es ist leider ein Fehler aufgetreten.\n Probier's später nochmal."),
    );
  }

  Widget _getLoadedContent(List<FeedItem> feedItems) {
    return ListView.builder(
      itemCount: feedItems.length,
      itemBuilder: (BuildContext context, int index) => FeedItemWidget(feedItems[index]),
    );
  }
}