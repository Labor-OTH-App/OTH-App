import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_state.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:oth_app/widgets/job_market/job_item_widget.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class JobMarketFavoritesScreen extends StatefulWidget {
  static const routeName = '/job_market_favorites_screen';

  const JobMarketFavoritesScreen({Key key}) : super(key: key);

  @override
  _JobMarketFavoritesScreenState createState() =>
      _JobMarketFavoritesScreenState();
}

enum ConfirmAction { CANCEL, ACCEPT }

class _JobMarketFavoritesScreenState extends State<JobMarketFavoritesScreen> {
  AppLocalizations _loc;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: _appBarView(),
      body: _jobItemsListView(),
    );
  }

  Widget _appBarView() => AppBar(
        title: Text(_loc.job_market_favorites_title.toUpperCase()),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final ConfirmAction action = await _asyncConfirmDialog(context);

              setState(() {
                if (action == ConfirmAction.ACCEPT) {
                  BlocProvider.of<JobMarketBloc>(context)
                      .add(DeleteFavourites());
                }
              });
            },
          )
        ],
      );

  Widget _jobItemsListView() {
    return BlocBuilder(
      bloc: BlocProvider.of<JobMarketBloc>(context),
      builder: (BuildContext context, JobMarketState state) {
        if (state is JobMarketUninitialized) {
          return _getLoadingContent();
        } else if (state is JobMarketLoading) {
          return _getLoadingContent();
        } else if (state is JobMarketLoaded) {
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
      itemBuilder: (BuildContext context, int index) => JobItemWidget(
          jobItem: favoriteJobItems[index],
          isFavorite: favoriteJobItems[index].isFavorite,
          showDeleteDialog: true),
    );
  }

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getErrorContent() {
    return Center(
        child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        _loc.job_market_favorites_loading_error,
        textAlign: TextAlign.center,
      ),
    ));
  }

  Future _asyncConfirmDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // user must tap button for close dialog!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(_loc.job_market_favorites_alert_remove_title),
          content: Text(_loc.job_market_favorites_alert_remove_content),
          actions: [
            TextButton(
              child: Text(_loc.job_market_favorites_alert_remove_cancel),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.CANCEL);
              },
            ),
            TextButton(
              child: Text(_loc.job_market_favorites_alert_remove_okay),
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
