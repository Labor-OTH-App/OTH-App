import 'package:flutter/material.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/screens/calendar/event_detail_screen.dart';

class CalendarSearchDelegate extends SearchDelegate<String> {
  CalendarSearchDelegate() : super(searchFieldLabel: 'Suche');

  Widget _buildCalendarSearchingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const <Widget>[
          CircularProgressIndicator(
            backgroundColor: Colors.black,
          ),
          SizedBox(
            height: 10.0,
          ),
          Text('Suche nach Veranstaltungen...', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildDefaultErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const <Widget>[
          Icon(
            Icons.error,
            size: 60.0,
          ),
          SizedBox(
            height: 10.0,
          ),
          Text('Fehler beim Laden der Veranstaltungen...',
              style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildCalendarEventsSearchResultsState(List<Event> events) {
    List<Event> eventsInFuture = [];
    List<Event> eventsInPast = [];
    DateTime now = DateTime.now();
    for (Event e in events) {
      if (e.startTime.difference(now).isNegative) {
        eventsInPast.add(e);
      } else {
        eventsInFuture.add(e);
      }
    }
    eventsInPast.sort((e1, e2) =>
        e2.startTime.difference(now).compareTo(e1.startTime.difference(now)));
    events = eventsInFuture + eventsInPast;
    if (events.isNotEmpty) {
      return ListView(
        primary: true,
        children: [
          eventsInFuture.isNotEmpty
              ? _buildTitle("Bevorstehende Veranstaltungen:")
              : Container(),
          eventsInFuture.isNotEmpty
              ? _buildEvents(eventsInFuture)
              : Container(),
          eventsInPast.isNotEmpty
              ? _buildTitle("Vergangene Veranstaltungen:")
              : Container(),
          eventsInPast.isNotEmpty ? _buildEvents(eventsInPast) : Container(),
        ],
      );
    } else {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.search,
              size: 60.0,
            ),
            const SizedBox(
              height: 10.0,
            ),
            Text(
              'Leider keine Veranstaltung mit dem Namen \'$query\' gefunden...',
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
  }

  Widget _buildTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 8.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildEvents(List<Event> events) {
    return ListView.separated(
      primary: false,
      shrinkWrap: true,
      itemCount: events.length,
      itemBuilder: (context, index) {
        Event event = events[index];
        return ListTile(
          isThreeLine: true,
          title: Text(event.name),
          subtitle: Text(DateHelper.getFormattedDateString(event)),
          onTap: () => Navigator.pushNamed(context, EventDetailScreen.routeName,
              arguments: event),
        );
      },
      separatorBuilder: (context, index) {
        return const Divider(
          color: Colors.black,
        );
      },
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return <Widget>[
      IconButton(
        tooltip: 'Löschen',
        icon: const Icon((Icons.clear)),
        onPressed: () {
          query = '';
          showSuggestions(context);
        },
      )
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      tooltip: "Zurück",
      icon: AnimatedIcon(
          icon: AnimatedIcons.menu_arrow, progress: transitionAnimation),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder(
      future: CalendarStore.instance.getSearchedEvents(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildCalendarSearchingState();
        }
        if (snapshot.hasData ?? false) {
          List<Event> events = snapshot.data;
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
  Widget buildSuggestions(BuildContext context) {
    return Container();
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    assert(context != null);
    final newTextTheme = Theme.of(context)
        .textTheme
        .apply(bodyColor: Colors.white, displayColor: Colors.white);
    final ThemeData theme = Theme.of(context).copyWith(
        textTheme: newTextTheme,
        inputDecorationTheme: InputDecorationTheme(
            hintStyle: Theme.of(context)
                .textTheme
                .headline6
                .copyWith(color: Colors.white70)));
    assert(theme != null);
    return theme;
  }
}
