import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/data/data_state.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/data/job_market/job_market_favorite_jobs_store.dart';
import 'package:oth_app/data/job_market/job_market_store.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/widgets/job_market/job_item_widget.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class JobMarketFavoritesScreen extends StatefulWidget {
  static const routeName = "/job_market_favorites_screen";

  @override
  _JobMarketFavoritesScreenState createState() =>
      _JobMarketFavoritesScreenState();
}

enum ConfirmAction { CANCEL, ACCEPT }

class _JobMarketFavoritesScreenState extends State<JobMarketFavoritesScreen> {
  final JobMarketFavoriteJobsStore _jobMarketFavoriteJobsStore =
      JobMarketFavoriteJobsStore.instance;
  Completer<void> _refreshCompleter;

  @override
  void initState() {
    _refreshCompleter = Completer<void>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: new RefreshIndicator(
        color: Theme.of(context).primaryColor,
        child: _jobItemsListView(),
        onRefresh: _refresh,
      ),
    );
  }

  Widget _appBarView() => AppBar(
        title: Text("MARKIERT"),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () async {
              final ConfirmAction action = await _asyncConfirmDialog(context);

              setState(() {
                if (action == ConfirmAction.ACCEPT) {
                  _jobMarketFavoriteJobsStore.deleteAll();
                  BlocProvider.of<JobMarketBloc>(context).add(UpdateJobMarket());
                }
              });
            },
          )
        ],
      );

  Future _refresh() async {
    BlocProvider.of<JobMarketBloc>(context).add(UpdateJobMarket());
    return _refreshCompleter.future;
  }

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

  Widget _jobItemsListView() {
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

          return _getLoadedContent(state.favoriteJobItems);
        } else if (state is DataFailed) {
          return _getErrorContent();
        }

        return _getErrorContent();
      },
    );
  }

  Widget _getLoadedContent(List<JobItem> favoriteJobItems) {
    return ListView.builder(
      key: Key(favoriteJobItems.length.toString()),
      itemCount: favoriteJobItems.length,
      itemBuilder: (BuildContext context, int index) =>
          JobItemWidget(favoriteJobItems[index]),
    );
  }

  Future _asyncConfirmDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // user must tap button for close dialog!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Favoriten löschen?'),
          content: const Text('Sollen alle Favoriten gelöscht werden?'),
          actions: [
            FlatButton(
              child: const Text('ABBRECHEN'),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.CANCEL);
              },
            ),
            FlatButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.ACCEPT);
              },
            )
          ],
        );
      },
    );
  }
}
