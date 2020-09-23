import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/data/data_state.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/widgets/job_market/job_item_widget.dart';
import 'package:oth_app/widgets/job_market/job_market_search_widget.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class JobMarketScreen extends StatefulWidget {
  static const routeName = "/job_market_screen";

  @override
  _JobMarketScreenState createState() => _JobMarketScreenState();
}

class _JobMarketScreenState extends State<JobMarketScreen> {
  Completer<void> _refreshCompleter;

  @override
  void initState() {
    _refreshCompleter = Completer<void>();

    super.initState();
  }

  Future _refresh() async {
    BlocProvider.of<JobMarketBloc>(context).add(UpdateJobMarket());
    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: new Column(
        children: <Widget>[
          Container(
            child: JobMarketSearchWidget(),
          ),
          Expanded(
            child: new RefreshIndicator(
              color: Theme.of(context).primaryColor,
              child: _jobItemsListView(),
              onRefresh: _refresh,
            ),
          ),
        ],
      ),
    );
  }

  Widget _appBarView() => AppBar(
        title: Text("JOBBÖRSE"),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              _openFavoriteJobs(context);
            },
          )
        ],
      );

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
          "Ups! Es ist leider ein Fehler aufgetreten.\n Probier's später nochmal."),
    );
  }

/*  Widget _jobItemsListView() {
    return BlocBuilder(
      bloc: BlocProvider.of<JobMarketBloc>(context),
      builder: (BuildContext context, JobMarketState state) {
        if (state is JobMarketUninitialized) {
          return _getLoadingContent();
        } else if (state is JobMarketLoading) {
          return _getLoadingContent();
        } else if (state is JobMarketLoaded) {
          _refreshCompleter.complete();
          _refreshCompleter = Completer();

          return _getLoadedContent(state.jobItems);
        } else if (state is JobMarketFailed) {
          return _getErrorContent();
        }

        return _getErrorContent();
      },
    );
  }*/

  Widget _getLoadedContent(List<JobItem> jobItems) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: jobItems.length,
      itemBuilder: (BuildContext context, int index) =>
          JobItemWidget(jobItems[index]),
    );
  }

  Widget buildUiOnState(BuildContext context, JobMarketState state) {
    print('bloc listener in job_market_screen: $state');
    if (state is JobMarketUninitialized) {
      return _getLoadingContent();
    } else if (state is JobMarketLoading) {
      return _getLoadingContent();
    } else if (state is JobMarketLoaded) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getLoadedContent(state.jobItems);
    } else if (state is JobMarketFailed) {
      return _getErrorContent();
    }
    return _getErrorContent();
  }
  Widget _jobItemsListView() {
    return BlocConsumer(
        bloc: BlocProvider.of<JobMarketBloc>(context),
        listener: buildUiOnState,
        builder: buildUiOnState,
    );
  }

  void _openFavoriteJobs(BuildContext context) {
    Navigator.pushNamed(context, JobMarketFavoritesScreen.routeName);
  }
}
