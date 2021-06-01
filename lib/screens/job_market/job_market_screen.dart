import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/helpers/job_market/job_market_helper.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/widgets/job_market/job_item_widget.dart';
import 'package:oth_app/widgets/job_market/job_market_search_widget.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JobMarketScreen extends StatefulWidget {
  static const routeName = "/job_market_screen";

  @override
  _JobMarketScreenState createState() {
    _saveLastVisitedDate();
    return _JobMarketScreenState();
  }

  static Future<void> _saveLastVisitedDate() async {
    int timestamp = DateTime.now().millisecondsSinceEpoch;
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('last_visited_job_market', timestamp);
  }

  static Future<DateTime> getLastVisitedDate() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('last_visited_job_market')) {
      int timestamp = prefs.getInt('last_visited_job_market');
      DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return dateTime;
    } else {
      return DateTime.utc(2000, 1, 1);
    }
  }
}

class _JobMarketScreenState extends State<JobMarketScreen> {
  Completer<void> _refreshCompleter;

  JobFilter _selectedFilter;

  _JobMarketScreenState() {
    if (_selectedFilter == null)
      _selectedFilter = new JobFilter(
          jobTitle: "",
          industries: new List.empty(growable: true),
          jobTypes: new List.empty(growable: true),
          country: "",
          faculty: null);
  }

  @override
  void initState() {
    _refreshCompleter = Completer<void>();

    super.initState();
  }

  Future _refresh() async {
    BlocProvider.of<JobMarketBloc>(context).add(UpdateJobMarket(
      jobTitle:
          _selectedFilter.jobTitle == null ? "" : _selectedFilter.jobTitle,
      type: _selectedFilter.jobTypes == null
          ? null
          : JobMarketHelper.jobTypeListToIdList(_selectedFilter.jobTypes),
      faculty: _selectedFilter.faculty == null
          ? ""
          : _selectedFilter.faculty.identifier,
      industries: _selectedFilter.industries == null
          ? null
          : JobMarketHelper.jobIndustryListToIdList(_selectedFilter.industries),
      //_selectedFilter.industries.toList(),
      country: _selectedFilter.country == null ? "" : _selectedFilter.country,
    ));

    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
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
                    child: _jobItemsListView(),
                    onRefresh: _refresh,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildUiOnState(BuildContext context, JobMarketState state) {
    if (state is JobMarketUninitialized) {
      return _getLoadingContent();
    } else if (state is JobMarketLoading) {
      return _getLoadingContent();
    } else if (state is JobMarketLoaded) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      if (state.jobItems.length == 0) {
        return _getNoContent();
      }
      return _getLoadedContent(state.jobItems);
    } else if (state is JobMarketFailed) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getErrorContent();
    }
    _refreshCompleter.complete();
    _refreshCompleter = Completer();
    return _getErrorContent();
  }

  Widget _jobItemsListView() {
    return BlocConsumer(
      bloc: BlocProvider.of<JobMarketBloc>(context),
      listener: buildUiOnState,
      builder: buildUiOnState,
    );
  }

  Widget _appBarView() => AppBar(
        title: Text("JOBBÖRSE"),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () => Navigator.pushNamed(
                context, JobMarketFavoritesScreen.routeName),
          )
        ],
      );

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getErrorContent() {
    return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
                padding: EdgeInsets.fromLTRB(10, 20, 10, 0),
                child: Center(
                  child: Text(
                      'Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.',
                      textAlign: TextAlign.center
                  ),
                ),
            ),
            CircleAvatar(
              radius: 28,
              backgroundColor: Color(int.parse("0xffcfd1d1")),
              child:IconButton(
                icon: Icon(Icons.refresh_outlined, size: 30, color: Colors.black),
                tooltip: 'Refresh',
                onPressed: _refresh,
              ),
            )
          ]
      ),
    );
  }

  Widget _getNoContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        "Es wurden keine Jobs für den ausgewählten Filter gefunden.",
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _getLoadedContent(List<JobItem> jobItems) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: jobItems.length,
      itemBuilder: (BuildContext context, int index) =>
          JobItemWidget(jobItems[index], false),
    );
  }

  Widget _jobMarketSearchWidget() {
    return BlocBuilder(
      bloc: BlocProvider.of<MetaDataBloc>(context),
      builder: buildFilterOnState,
    );
  }

  Widget buildFilterOnState(BuildContext context, MetaDataState state) {
    if (state is MetaDataUninitialized) {
      return _getLoadingContent();
    } else if (state is MetaDataLoading) {
      return _getLoadingContent();
    } else if (state is MetaDataLoaded) {
      _selectedFilter = state.selectedFilter;
      return _buildSearchWidget(state.jobFilterOptions, state.selectedFilter);
    } else if (state is MetaDataLoadingError) {
      return SizedBox.shrink(); // return empty text instead of error content because otherwise the error msg will be displayed twice
    }
    return SizedBox.shrink(); // return empty text instead of error content because otherwise the error msg will be displayed twice


  }

  Widget _buildSearchWidget(
      JobFilterOptions filterOptions, JobFilter selectedFilter) {
    return JobMarketSearchWidget(
        filterOptions: filterOptions, selectedFilter: selectedFilter);
  }
}
