import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CandidateFavoritesScreen extends StatefulWidget {
  static const routeName = "/candidate_favorites_screen";

  @override
  _CandidateFavoritesScreenState createState() {
    return _CandidateFavoritesScreenState();
  }

}

class _CandidateFavoritesScreenState extends State<CandidateFavoritesScreen> {

  _CandidateFavoritesScreenState() {
    //
  }

  @override
  void initState() {
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    //_refresh();
    return Scaffold(
      appBar: _appBarView(),
      body: new GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(new FocusNode());
        },
        child: SingleChildScrollView(
          child: Container(
            // Display height - height of the appbar - height of the status bar of the mobile phone. This is done to only allow scrolling when the keyboard is open
            height: MediaQuery.of(context).size.height -
                AppBar().preferredSize.height -
                MediaQuery.of(context).padding.top,
            width: MediaQuery.of(context).size.width,
            child: Column(
              children: <Widget>[
                Container(
                  child: _jobMarketSearchWidget(),
                ),
                Expanded(
                  child: new RefreshIndicator(
                    color: Theme.of(context).primaryColor,
                    //   child: _jobItemsListView(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _appBarView() => AppBar(
    title: Text("KANDIDAT:INNEN"),
    centerTitle: true,
    actions: <Widget>[
      IconButton(
        icon: const Icon(Icons.bookmark),
        onPressed: () => Navigator.pushNamed(
            context, JobMarketFavoritesScreen.routeName), // TODO CANDIDATEFAVORITESCREEN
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
          "Ups! Es ist leider ein Fehler aufgetreten.\n Probier's später nochmal.",
          textAlign: TextAlign.center),
    );
  }

  /**
  Widget _getLoadedContent(List<JobItem> jobItems) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: jobItems.length,
      itemBuilder: (BuildContext context, int index) =>
          JobItemWidget(jobItems[index], false),
    );
  }
      */

  Widget _jobMarketSearchWidget() {
    return BlocBuilder(
      bloc: BlocProvider.of<MetaDataBloc>(context),
    );
  }

  /**
  Widget _buildSearchWidget(
      JobFilterOptions filterOptions, JobFilter selectedFilter) {
    return JobMarketSearchWidget(
        filterOptions: filterOptions, selectedFilter: selectedFilter);
  }
      */
}
