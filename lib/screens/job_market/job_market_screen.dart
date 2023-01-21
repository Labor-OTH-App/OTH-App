import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/helpers/job_market/job_market_helper.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/widgets/job_market/job_item_widget.dart';
import 'package:oth_app/widgets/job_market/job_market_search_widget.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JobMarketScreen extends StatefulWidget {
  static const routeName = '/job_market_screen';

  const JobMarketScreen({Key key}) : super(key: key);

  @override
  State<JobMarketScreen> createState() => _JobMarketScreenState();

  static Future<DateTime> getLastVisitedDate() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('last_visited_job_market')) {
      final int timestamp = prefs.getInt('last_visited_job_market');
      final DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      return dateTime;
    } else {
      return DateTime.utc(2000);
    }
  }
}

class _JobMarketScreenState extends State<JobMarketScreen> {
  AppLocalizations _loc;
  Completer<void> _refreshCompleter;

  JobFilter _selectedFilter;

  _JobMarketScreenState() {
    _selectedFilter ??= JobFilter(
      jobTitle: '',
      industries: List.empty(growable: true),
      jobTypes: List.empty(growable: true),
      country: '',
    );
  }

  @override
  void initState() {
    _refreshCompleter = Completer<void>();
    unawaited(_saveLastVisitedDate());
    super.initState();
  }

  Future<void> _refresh() async {
    BlocProvider.of<JobMarketBloc>(context).add(
      UpdateJobMarket(
        jobTitle: _selectedFilter.jobTitle ?? '',
        type: _selectedFilter.jobTypes == null
            ? null
            : jobTypeListToIdList(_selectedFilter.jobTypes),
        faculty: _selectedFilter.faculty == null
            ? ''
            : _selectedFilter.faculty.identifier,
        industries: _selectedFilter.industries == null
            ? null
            : jobIndustryListToIdList(_selectedFilter.industries),
        //_selectedFilter.industries.toList(),
        country: _selectedFilter.country ?? '',
      ),
    );

    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: _appBarView(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        child: SingleChildScrollView(
          child: SizedBox(
            // Display height - height of the appbar - height of the status bar
            // of the mobile phone. This is done to only allow scrolling
            // when the keyboard is open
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
                  child: RefreshIndicator(
                    color: Theme.of(context).primaryColor,
                    onRefresh: _refresh,
                    child: _jobItemsListView(),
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
      if (state.jobItems.isEmpty) {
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

  Widget _jobItemsListView() => BlocConsumer(
        bloc: BlocProvider.of<JobMarketBloc>(context),
        listener: buildUiOnState,
        builder: buildUiOnState,
      );

  Widget _appBarView() => AppBar(
        title: Text(_loc.job_market_title.toUpperCase()),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () async => Navigator.pushNamed(
              context,
              JobMarketFavoritesScreen.routeName,
            ),
          )
        ],
      );

  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  Widget _getErrorContent() => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              child: Center(
                child: Text(
                  _loc.job_market_loading_error,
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
                tooltip: _loc.job_market_tooltip_refresh,
                onPressed: _refresh,
              ),
            )
          ],
        ),
      );

  Widget _getNoContent() => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          _loc.job_market_filter_no_results,
          textAlign: TextAlign.center,
        ),
      );

  Widget _getLoadedContent(List<JobItem> jobItems) => ListView.builder(
        shrinkWrap: true,
        itemCount: jobItems.length,
        itemBuilder: (context, index) => JobItemWidget(
          jobItem: jobItems[index],
          isFavorite: jobItems[index].isFavorite,
          showDeleteDialog: false,
        ),
      );

  Widget _jobMarketSearchWidget() => BlocBuilder(
        bloc: BlocProvider.of<MetaDataBloc>(context),
        builder: buildFilterOnState,
      );

  Widget buildFilterOnState(BuildContext context, MetaDataState state) {
    if (state is MetaDataUninitialized) {
      return _getLoadingContent();
    } else if (state is MetaDataLoading) {
      return _getLoadingContent();
    } else if (state is MetaDataLoaded) {
      _selectedFilter = state.selectedFilter;
      return _buildSearchWidget(state.jobFilterOptions, state.selectedFilter);
    } else if (state is MetaDataLoadingError) {
      // return empty text instead of error content because otherwise
      // the error msg will be displayed twice
      return const SizedBox.shrink();
    }
    // return empty text instead of error content because otherwise
    // the error msg will be displayed twice
    return const SizedBox.shrink();
  }

  Widget _buildSearchWidget(
    JobFilterOptions filterOptions,
    JobFilter selectedFilter,
  ) =>
      JobMarketSearchWidget(
        filterOptions: filterOptions,
        selectedFilter: selectedFilter,
      );

  static Future<void> _saveLastVisitedDate() async {
    final int timestamp = DateTime.now().millisecondsSinceEpoch;
    final prefs = await SharedPreferences.getInstance();
    unawaited(prefs.setInt('last_visited_job_market', timestamp));
  }
}
