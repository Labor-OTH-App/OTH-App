import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/screens/calendar/event_detail_screen.dart';

class CalendarSearchDelegate extends SearchDelegate<String> {
  CalendarSearchDelegate() : super(searchFieldLabel: 'Suche');

  AppLocalizations _loc;

  Widget _buildCalendarSearchingState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const CircularProgressIndicator(backgroundColor: Colors.black),
            const SizedBox(height: 10),
            Text(
              _loc.calendar_search_searching,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      );

  Widget _buildDefaultErrorState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.error, size: 60),
            const SizedBox(height: 10),
            Text(
              _loc.calendar_search_searching_error,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      );

  Widget _buildCalendarEventsSearchResultsState(List<Event> events) {
    final eventsInFuture = <Event>[];
    final eventsInPast = <Event>[];
    final now = DateTime.now();
    for (final e in events) {
      if (e.startTime.difference(now).isNegative) {
        eventsInPast.add(e);
      } else {
        eventsInFuture.add(e);
      }
    }
    eventsInPast.sort(
      (e1, e2) =>
          e2.startTime.difference(now).compareTo(e1.startTime.difference(now)),
    );
    if (eventsInPast.isNotEmpty && eventsInFuture.isNotEmpty) {
      return ListView(
        primary: true,
        children: <Widget>[
          if (eventsInFuture.isNotEmpty)
            _buildTitle('${_loc.calendar_search_upcoming_events}:')
          else
            Container(),
          if (eventsInFuture.isNotEmpty)
            _buildEvents(eventsInFuture)
          else
            Container(),
          if (eventsInPast.isNotEmpty)
            _buildTitle('${_loc.calendar_search_past_events}:')
          else
            Container(),
          if (eventsInPast.isNotEmpty)
            _buildEvents(eventsInPast)
          else
            Container(),
        ],
      );
    } else {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.search,
              size: 60,
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              '${_loc.calendar_search_query_not_found_1} \'$query\''
              ' ${_loc.calendar_search_query_not_found_2}',
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
  }

  Widget _buildTitle(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      );

  Widget _buildEvents(List<Event> events) => ListView.separated(
        primary: false,
        shrinkWrap: true,
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return ListTile(
            isThreeLine: true,
            title: Text(event.name),
            subtitle: Text(getFormattedDateString(context, event)),
            onTap: () async => Navigator.pushNamed(
              context,
              EventDetailScreen.routeName,
              arguments: event,
            ),
          );
        },
        separatorBuilder: (context, index) => const Divider(
          color: Colors.black,
        ),
      );

  @override
  List<Widget> buildActions(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return <Widget>[
      IconButton(
        tooltip: _loc.calendar_search_delete,
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
          showSuggestions(context);
        },
      )
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return IconButton(
      tooltip: _loc.calendar_search_back,
      icon: AnimatedIcon(
        icon: AnimatedIcons.menu_arrow,
        progress: transitionAnimation,
      ),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return FutureBuilder(
      // Future has to be used for the FutureBuilder
      // ignore: discarded_futures
      future: CalendarStore.instance.getSearchedEvents(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildCalendarSearchingState();
        }
        if (snapshot.hasData ?? false) {
          final List<Event> events = snapshot.data;
          return _buildCalendarEventsSearchResultsState(events);
        }
        if (snapshot.hasError ?? false) {
          return _buildDefaultErrorState();
        }
        return Container();
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) => Container();

  @override
  ThemeData appBarTheme(BuildContext context) {
    assert(context != null, 'context must not be null');
    final newTextTheme = Theme.of(context)
        .textTheme
        .apply(bodyColor: Colors.white, displayColor: Colors.white);
    final theme = Theme.of(context).copyWith(
      textTheme: newTextTheme,
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: Theme.of(context)
            .textTheme
            .titleLarge
            .copyWith(color: Colors.white70),
      ),
    );
    assert(theme != null, 'Theme must not be null');
    return theme;
  }
}
