import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_state.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/screens/calendar/calendar.dart';
import 'package:oth_app/screens/calendar/event_detail_screen.dart';
import 'package:oth_app/widgets/calendar/event_list_tile.dart';
import 'package:oth_app/widgets/calendar/event_category_dialog.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CalendarOverviewScreen extends StatefulWidget {
  static const routeName = '/calendar-overview-screen';

  @override
  _CalendarOverviewScreenState createState() => _CalendarOverviewScreenState();
}

class _CalendarOverviewScreenState extends State<CalendarOverviewScreen> {

  final _days = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'];
  final _calendarDayColor = Color.fromRGBO(196, 196, 196, 1);
  final _secondEventTileColor = Color.fromRGBO(224, 224, 224, 1);

  DateTime _selectedDate;
  ScrollController _scrollController;
  List<Event> _allEvents;
  List<Event> _eventsOfMonth = [];
  List<String> _filters;
  Map<DateTime, List<Event>> _eventsMappedToDays = {};
  Map<DateTime, double> _scrollingOffsets = {};

  @override
  void initState() {
    super.initState();
    DateTime now = DateTime.now();
    _selectedDate = DateTime.utc(now.year, now.month, now.day, 12);
    _scrollController = ScrollController();
  }

  void _setNewDate(DateTime newDate) {
    setState(() {
      _selectedDate = newDate;
    });
    _setEventsOfMonth();
    _setScrollingOffsetsAndGroupedEvents();
  }

  void _setInitialScrollingOffset() {
    if (_scrollingOffsets.length > 0) {
      DateTime temp;
      for (int i = _selectedDate.day; i <=
          _scrollingOffsets.keys.last.day; i++) {
        temp = DateTime.utc(_selectedDate.year, _selectedDate.month, i, 12);
        if (_scrollingOffsets[temp] != null) {
          _scrollController =
              ScrollController(initialScrollOffset: _scrollingOffsets[temp]);
          break;
        }
      }
    }
  }

  void _openSearchScreen() async {
    await showSearch(
        context: context, delegate: _MySearchDelegate());
  }

  void _showFilterDialog() {
    showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return EventCategoryDialog(selectedDate: _selectedDate,);
        }
    );
  }

  void _scrollToOffset([double offset]) {
    // check if offset is given
    if(offset == null) {
      // scroll to cached offset of selected day
      double offsetValue;
      // check if there are stored offsets for the current month
      if (_scrollingOffsets != null && _scrollingOffsets.length > 0) {
        DateTime temp;
        // check if there is an offset stored later then the currently selected day
        if (_selectedDate.day <= _scrollingOffsets.keys.last.day) {
          for (int i = _selectedDate.day; i <=
              _scrollingOffsets.keys.last.day; i++) {
            // scroll to the next stored offset or to max extent of the list
            temp = DateTime.utc(_selectedDate.year, _selectedDate.month, i, 12);
            offsetValue = _scrollingOffsets[temp];
            if (offsetValue != null) {
              // check if offset is too high
              if (offsetValue < _scrollController.position.maxScrollExtent)
                _scrollController.jumpTo(offsetValue);
              else
                _scrollController.jumpTo(
                    _scrollController.position.maxScrollExtent);
              break;
            }
          }
        } else {
          // scroll to the offset stored before the currently selected day
          for (int i = _selectedDate.day; i >=
              _scrollingOffsets.keys.first.day; i--) {
            temp = DateTime.utc(_selectedDate.year, _selectedDate.month, i, 12);
            offsetValue = _scrollingOffsets[temp];
            if (offsetValue != null) {
              // check if offset is too high
              if (offsetValue < _scrollController.position.maxScrollExtent)
                _scrollController.jumpTo(offsetValue);
              else
                _scrollController.jumpTo(
                    _scrollController.position.maxScrollExtent);
              break;
            }
          }
        }
      }
    } else
      _scrollController.jumpTo(offset);
  }

  void _setEventsOfMonth() {
    // clear current list of events
    _eventsOfMonth.clear();
    _allEvents.forEach((event) {
      if(event.startTime.year == _selectedDate.year && event.startTime.month == _selectedDate.month) {
        if(_filters != null) {
          if (event.categories.any((category) {
            return _filters.contains(category);
          })) {
            _eventsOfMonth.add(event);
          }
        } else
          _eventsOfMonth.add(event);
      }
    });
  }

  void _setScrollingOffsetsAndGroupedEvents() {
    _scrollingOffsets.clear();
    _eventsMappedToDays.clear();
    if(_eventsOfMonth.length > 0) {
      List<Event> eventsOfDay = [];
      double offset = 0.0;
      final double listTileHeight = 68.0;
      _scrollingOffsets.addAll({
        DateTime.utc(
            _eventsOfMonth[0].startTime.year, _eventsOfMonth[0].startTime.month,
            _eventsOfMonth[0].startTime.day, 12): 0.0
      });
      for (int i = 0; i < _eventsOfMonth.length; i++) {
        Event currentEvent = _eventsOfMonth[i];
        if (i == 0) {
          eventsOfDay.add(currentEvent);
          offset += listTileHeight;
        } else
        if (currentEvent.startTime.day == _eventsOfMonth[i - 1].startTime.day) {
          eventsOfDay.add(currentEvent);
          offset += listTileHeight;
        } else {
          _eventsMappedToDays.addAll(
              {_eventsOfMonth[i - 1].startTime: eventsOfDay});
          eventsOfDay = [];
          eventsOfDay.add(currentEvent);
          offset += 42;
          _scrollingOffsets.addAll({
            DateTime.utc(
                currentEvent.startTime.year, currentEvent.startTime.month,
                currentEvent.startTime.day, 12): offset
          });
          offset += listTileHeight;
        }
        if (i == _eventsOfMonth.length - 1)
          _eventsMappedToDays.addAll({currentEvent.startTime: eventsOfDay});
      }
    }
  }

  Widget _buildAppBar() {
    return AppBar(
      title: const Center(child: Text('KALENDER')),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: 'Suche für die Veranstaltungen',
          onPressed: _openSearchScreen,
        ),
        IconButton(
          icon: const Icon(Icons.filter_list),
          tooltip: 'Filter für die Veranstaltungen',
          onPressed: () {
            _showFilterDialog();
            print('filter pressed');
          },
        )
      ],
    );
  }

  Widget _buildCardWithEventTiles(List<Event> eventsOfDay) {
    List<EventTile> eventTiles = [];
    bool roundedCorners;
    for(int i = 0; i < eventsOfDay.length; i++) {
      // Rounded corners for last event tile
      roundedCorners = i + 1 == eventsOfDay.length ? true : false;
      // different color for every 2nd event
      i % 2 == 1 ?
      eventTiles.add(EventTile(color: _secondEventTileColor, event: eventsOfDay[i], roundedCorners: roundedCorners,))
          : eventTiles.add(EventTile(color: Colors.white, event: eventsOfDay[i], roundedCorners: roundedCorners));
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, left: 3.0),
      child: Card(
        elevation: 8.0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
              Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 26.0),
          child: Column(
              children: eventTiles
          ),
        ),
      ),
    );
  }

  Widget _buildCardWithNameOfDay(DateTime day) {
    return Padding(
      padding: const EdgeInsets.only(top: 5.5, left: 7.0),
      child: Container(
        width: MediaQuery
            .of(context)
            .size
            .width,
        height: 42,
        child: Card(
          elevation: 5,
          color: Theme.of(context).primaryColor,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
                Radius.circular(8)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 42, vertical: 7),
            child: Text(_days[day.weekday - 1],
              style: const TextStyle(fontSize: 16,
                  letterSpacing: 1.2,
                  color: Colors.white),),
          ),
        ),
      ),
    );
  }

  Widget _buildCircleWithDayNumber(DateTime day) {
    return Container(
      height: 50,
      width: 50,
      child: Card(
        elevation: 5,
        color: _calendarDayColor,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25)
        ),
        child: Align(
            alignment: Alignment.center,
            child: Text(day.day.toString(),
              style: TextStyle(fontSize: 18),)
        ),
      ),
    );
  }

  Widget _buildSingleEventBlock(DateTime day, List<Event> eventsOfDay) {
    return Stack(
      children: <Widget>[
        // Card with events of day
        _buildCardWithEventTiles(eventsOfDay),
        // Divider inform of the day name
        _buildCardWithNameOfDay(day),
        // Divider inform of the day
        _buildCircleWithDayNumber(day)
      ],
    );
  }

  Widget _buildCalendarLoadingState() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          LoadingIndicator(context).get(),
          SizedBox(height: 10.0,),
          Text('Lade Veranstaltungen...', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildCalendarLoadedState() {
    _setInitialScrollingOffset();
    List<MapEntry> entries = _eventsMappedToDays.entries.toList();
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: ListView.builder(
            controller: _scrollController,
            itemCount: entries.length,
            itemBuilder: (ctx, index) {
              return _buildSingleEventBlock(entries[index].key, entries[index].value);
            }
        ),
      ),
    );
  }

  Widget _buildDefaultErrorState() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.error, size: 60.0,),
          SizedBox(height: 10.0,),
          Text('Fehler beim Laden der Veranstaltungen...', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14.0, 14.0, 14.0, 0.0 ),
        child: Column(
          children: <Widget>[
            Calendar(scrollToOffset: _scrollToOffset, selectedDateCallback: _setNewDate,),
            BlocBuilder<CalendarBloc, CalendarState>(
              bloc: BlocProvider.of<CalendarBloc>(context),
              builder: (BuildContext context, CalendarState state) {
                if(state is CalendarLoading) {
                  return _buildCalendarLoadingState();
                } else if(state is CalendarLoaded) {
                  _allEvents = state.events;
                  _filters = state.filters;
                  _setEventsOfMonth();
                  _setScrollingOffsetsAndGroupedEvents();
                  return _buildCalendarLoadedState();
                }
                return _buildDefaultErrorState();
              }
            ),
          ],
        ),
      ),
    );
  }
}

class _MySearchDelegate extends SearchDelegate<String> {

  _MySearchDelegate() : super(searchFieldLabel: 'Suche');

  Widget _buildCalendarSearchingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          CircularProgressIndicator(backgroundColor: Colors.black,),
          SizedBox(height: 10.0,),
          Text('Suche nach Veranstaltungen...', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildDefaultErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.error, size: 60.0,),
          SizedBox(height: 10.0,),
          Text('Fehler beim Laden der Veranstaltungen...', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildCalendarEventsSearchResultsState(List<Event> events) {
    List<Event> eventsInFuture = [];
    List<Event> eventsInPast = [];
    DateTime now = DateTime.now();
    for(Event e in events) {
      if(e.startTime.difference(now).isNegative)
        eventsInPast.add(e);
      else
        eventsInFuture.add(e);
    }
    eventsInPast.sort((e1, e2) => e2.startTime.difference(now).compareTo(e1.startTime.difference(now)));
    events = eventsInFuture + eventsInPast;
    if(events.length > 0) {
      return ListView(
        primary: true,
        children: [
          eventsInFuture.length > 0 ? _buildTitle("Bevorstehende Veranstaltungen:") : Container(),
          eventsInFuture.length > 0 ? _buildEvents(eventsInFuture) : Container(),
          eventsInPast.length > 0 ? _buildTitle("Vergangene Veranstaltungen:") : Container(),
          eventsInPast.length > 0 ? _buildEvents(eventsInPast) : Container(),
        ],
      );
    } else {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.search, size: 60.0,),
            SizedBox(height: 10.0,),
            Text('Leider keine Veranstaltung mit dem Namen \'$query\' gefunden...', style: TextStyle(fontSize: 18), textAlign: TextAlign.center,),
          ],
        ),
      );
    }
  }

  Widget _buildTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 8.0),
      child: Text(text,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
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
          onTap: () => Navigator.pushNamed(context, EventDetailScreen.routeName, arguments: event),
        );
      },
      separatorBuilder: (context, index) {
        return Divider(color: Colors.black,);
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
        if(snapshot.connectionState == ConnectionState.waiting) {
          return _buildCalendarSearchingState();
        }
        if(snapshot.hasData ?? false) {
          List<Event> events = snapshot.data;
          return _buildCalendarEventsSearchResultsState(events);
        }
        if(snapshot.hasError ?? false) {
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
    final newTextTheme = Theme.of(context).textTheme.apply(bodyColor: Colors.white, displayColor: Colors.white);
    final ThemeData theme = Theme.of(context).copyWith(textTheme: newTextTheme, inputDecorationTheme: InputDecorationTheme(hintStyle: Theme.of(context).textTheme.headline6.copyWith(color: Colors.white70)));
    assert(theme != null);
    return theme;
  }
}