import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/data/data_state.dart';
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
    BlocProvider.of<DataBloc>(context).add(UpdateData());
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
              child: _jobItemsListView()
          )
        ],
      )
//          new RefreshIndicator(
//            color: Theme.of(context).primaryColor,
//            child: _jobItemsListView(),
//            onRefresh: _refresh,
//          ),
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

  Widget _jobItemsListView() {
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

          return _getLoadedContent(state.jobItems);
        } else if (state is DataFailed) {
          return _getErrorContent();
        }

        return _getErrorContent();
      },
    );
  }

  Widget _getLoadedContent(List<JobItem> jobItems) {
    jobItems = new List<JobItem>();
    jobItems.add(
        new JobItem(1, "Abschlussarbeit Online Marketing (m/w/d)", "logo", "url", "Eclipseina GmbH", 1.2, 1.3, "Regensburg",new DateTime(2019,12,5)));
    jobItems.add(
        new JobItem(2, "WERKSTUDENT (m/w/d) FUHRPARKVERWALTUNG", "logo", "url", "MVI Group AUTOMOTIVE GmbH", 1.2, 1.3, "Regensburg",new DateTime(2020,3,30)));
    jobItems.add(
        new JobItem(3, "ABSCHLUSSARBEIT ONLINE MARKETING (m/w/d)", "logo", "url", "Eclipseina GmbH", 1.2, 1.3, "Regensburg",new DateTime(2020,3,19)));
    jobItems.add(
        new JobItem(4, "BACHELOR- ODER MASTERARBEIT IM BEREICH IT", "logo", "url", "eeepcnews", 1.2, 1.3, "Regensburg",new DateTime(2020,3,15)));
    jobItems.add(
        new JobItem(5, "PRAKTIKUM- INNOVATIONSMANAGEMENT UND MARKETING", "logo", "url", "Continental Automotive GmbH", 1.2, 1.3, "Regensburg",new DateTime(2020,3,10)));


    return ListView.builder(
      shrinkWrap: true,
      itemCount: jobItems.length,
      itemBuilder: (BuildContext context, int index) =>
          JobItemWidget(jobItems[index]),
    );
  }

  void _openFavoriteJobs(BuildContext context) {
     Navigator.pushNamed(context, JobMarketFavoritesScreen.routeName);
  }
}
