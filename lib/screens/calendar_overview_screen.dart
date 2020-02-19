import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar_event.dart';
import 'package:oth_app/blocs/calendar_state.dart';
import 'package:oth_app/models/event.dart';
import 'package:oth_app/screens/event_detail_screen.dart';
import 'package:oth_app/widgets/event_list_tile.dart';
import 'package:oth_app/widgets/filter_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarOverviewScreen extends StatefulWidget {
  static const routeName = '/calendar-overview-screen';

  @override
  _CalendarOverviewScreenState createState() => _CalendarOverviewScreenState();
}

class _CalendarOverviewScreenState extends State<CalendarOverviewScreen> {

  final _months = ['JANUAR', 'FEBRUAR', 'MÄRZ', 'APRIL', 'MAI', 'JUNI', 'JULI', 'AUGUST', 'SEPTEMBER', 'OKTOBER', 'NOVEMBER', 'DEZEMBER'];
  final _days = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'];
  final _calendarDayColor = Color.fromRGBO(196, 196, 196, 1);
  final _calendarTodaySelectedDayColor = Color.fromRGBO(80, 80, 80, 1);
  final _secondEventTileColor = Color.fromRGBO(224, 224, 224, 1);

  var _calendarVisible = false;
  var _selectedMonth;
  Map<DateTime, double> _scrollingOffsets;
  DateTime _selectedDate;
  CalendarController _calendarController;
  ScrollController _scrollController;
  String query = '';

  @override
  void initState() {
    _initCalendarAndScrollToToday();
    super.initState();
    _calendarController = CalendarController();
    DateTime now = DateTime.now();
    _selectedDate = DateTime.utc(now.year, now.month, now.day, 12);
    _selectedMonth = _months[_selectedDate.month - 1];
    _scrollController = ScrollController();
    BlocProvider.of<CalendarBloc>(context).add(LoadEvents(_selectedDate));
  }

  @override
  void dispose() {
    _calendarController.dispose();
    super.dispose();
  }

  void _initCalendarAndScrollToToday() async {
    if(!await _checkForCalendarAlreadyExpanded()) {
      await Future.delayed(Duration(seconds: 1));
      setState(() {
        _calendarVisible = true;
      });
    }
    await Future.delayed(Duration(seconds: 1));
    if(_scrollingOffsets[_selectedDate] != null) {
      _scrollController.jumpTo(_scrollingOffsets[_selectedDate]);
    }
  }

  Future<void> _saveCalendarExpanded() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('calendarExpanded', true);
  }

  Future<bool> _checkForCalendarAlreadyExpanded() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey('calendarExpanded')) {
      return true;
    }
    return false;
  }

  Widget _buildAppBar() {
    return AppBar(
      title: const Center(child: Text('KALENDER')),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: 'Suche für die Veranstaltungen',
          onPressed: () async {
            final String selected = await showSearch(
              context: context, delegate: _MySearchDelegate());
            if(selected != null && selected != query) {
              setState(() {
                query = selected;
              });
            }
            if(selected == null) {
              BlocProvider.of<CalendarBloc>(context).add(LoadEventsOnlyOffline(_selectedDate));
            }
            print('search pressed');
          },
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

  void _showFilterDialog() {
    showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return FilterDialog(selectedDate: _selectedDate,);
        }
    );
  }

  Widget _buildCalendarTitle() {
    final calendarBloc = BlocProvider.of<CalendarBloc>(context);
    return Padding(
      padding: EdgeInsets.only(left: 4.0, right: 4.0),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: const BorderRadius.all(Radius.circular(8))
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white,),
              color: Theme.of(context).primaryColor,
              onPressed: () {
                DateTime newDate = DateTime(_selectedDate.month == 1 ? _selectedDate.year - 1 : _selectedDate.year, _selectedDate.month == 1 ? 12 : _selectedDate.month - 1, 1, 12);
                calendarBloc.add(LoadEventsOnlyOffline(newDate));
                _calendarController.setSelectedDay(newDate);
              },
            ),
            Expanded(
              child: FlatButton(
                child: Text(_selectedMonth + ' ' + _selectedDate.year.toString(), style: const TextStyle(color: Colors.white, letterSpacing: 1.5, fontSize: 18, fontWeight: FontWeight.normal),),
                onPressed: () {
                  setState(() {
                    _calendarVisible = !_calendarVisible;
                  });
                  if(_calendarVisible)_saveCalendarExpanded();
                  print('Month pressed');
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, color: Colors.white,),
              color: Theme.of(context).primaryColor,
              onPressed: () {
                DateTime newDate = DateTime(_selectedDate.month == 12 ? _selectedDate.year + 1 : _selectedDate.year, _selectedDate.month == 12 ? 1 : _selectedDate.month + 1, 1, 12);
                calendarBloc.add(LoadEventsOnlyOffline(newDate));
                _calendarController.setSelectedDay(newDate);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleMonthChange(DateTime first, DateTime last, CalendarFormat format) {
    _selectedDate = DateTime(first.year, first.month, first.day, 12);
    BlocProvider.of<CalendarBloc>(context).add(LoadEventsOnlyOffline(first));
    // update selected day of calendar to the first of the month
    _calendarController.setSelectedDay(_selectedDate);
    // update calendar title to the right month
    setState(() {
      _selectedMonth = _months[_selectedDate.month - 1];
    });
    // scroll to the top of the events list
    _scrollController.jumpTo(0.0);
  }

  Widget _buildCalendarDay(int day, Color color, bool border){
    return Padding(
      padding: EdgeInsets.all(border ? 3.5 : 4.0),
      child: Container(
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(30),
            border: border ? Border.all(
                color: _calendarTodaySelectedDayColor,
                width: 2.0
            ) : const Border()
        ),
        child: Align(
            alignment: Alignment.center,
            child: Text(day.toString(),
              style: TextStyle(fontSize: 14, color: color == _calendarTodaySelectedDayColor ? Colors.white : Colors.black),)
        ),
      ),
    );
  }

  Widget _buildCalendar(Map<DateTime, double> scrollingOffsets) {
    _scrollingOffsets = scrollingOffsets;
    return AnimatedCrossFade(
      crossFadeState: _calendarVisible ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: Duration(milliseconds: 500),
      firstChild: Container(),
      secondChild: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.only(top: 52.0),
          child: TableCalendar(
            locale: 'de_DE',
            calendarStyle: CalendarStyle(
              selectedColor: _calendarTodaySelectedDayColor,
              outsideDaysVisible: false,
              todayColor: _calendarDayColor,
            ),
            availableGestures: AvailableGestures.horizontalSwipe,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerVisible: false,
            onVisibleDaysChanged: _handleMonthChange,
            calendarController: _calendarController,
            initialSelectedDay: _selectedDate,
            onDaySelected: (DateTime date, List<dynamic> list) {
              _selectedDate = date;
              if(scrollingOffsets[_selectedDate] != null)
                _scrollController.jumpTo(scrollingOffsets[_selectedDate]);
            },
            builders: CalendarBuilders(
              dayBuilder: (context, date, _) => _buildCalendarDay(date.day, _calendarDayColor, false),
              selectedDayBuilder: (context, date, _) => _buildCalendarDay(date.day, _calendarTodaySelectedDayColor, true),
              todayDayBuilder: (context, date, _) => _buildCalendarDay(date.day, _calendarDayColor, true),
              dowWeekendBuilder: (context, day) {
                return Center(
                    child: Text(day, style: TextStyle(color: _calendarTodaySelectedDayColor, fontWeight: FontWeight.w500),)
                );
              },
              dowWeekdayBuilder: (context, day) {
                return Center(
                    child: Text(day, style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500),)
                );
              },
              markersBuilder: (context, date, events, holidays) {
                return [];
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarWidget(CalendarEventsLoaded state) {
    return Stack(
      children: <Widget>[
        // Calendar
        _buildCalendar(state.getScrollingOffsets),
        // Calendar title
        _buildCalendarTitle(),
      ],
    );
  }

  Widget _buildSingleEventBlock(DateTime day, List<Event> eventsOfDay) {
    List<Widget> tempEvents = [];
    bool roundedCorners;
    for(int i = 0; i < eventsOfDay.length; i++) {
      // Rounded corners for last event tile
      roundedCorners = i + 1 == eventsOfDay.length ? true : false;
      i % 2 == 1 ?
        tempEvents.add(EventTile(color: _secondEventTileColor, event: eventsOfDay[i], roundedCorners: roundedCorners,))
      : tempEvents.add(EventTile(color: Colors.white, event: eventsOfDay[i], roundedCorners: roundedCorners));
    }
    return Stack(
      children: <Widget>[
        // Card with events of day
        Padding(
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
                children: tempEvents
              ),
            ),
          ),
        ),
        // Divider inform of the day name
        Padding(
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
        ),
        // Divider inform of the day
        Container(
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
        )
      ],
    );
  }

  Widget _buildEventList(Map<DateTime, List<Event>> events) {
    List<MapEntry> entries = events.entries.toList();
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: ListView.builder(
          controller: _scrollController,
          itemCount: events.length,
          itemBuilder: (ctx, index) {
            return _buildSingleEventBlock(entries[index].key, entries[index].value);
          }
      ),
    );
  }

  Widget _buildCalendarLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          CircularProgressIndicator(backgroundColor: Colors.black,),
          SizedBox(height: 10.0,),
          Text('Lade Veranstaltungen...', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildCalendarEventsLoadedState(CalendarEventsLoaded state) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: <Widget>[
        _buildCalendarWidget(state),
        // Events
        Expanded(
          child: _buildEventList(state.getEventsMappedToDays),
        ),
      ],
    );
  }

  Widget _buildOfflineWarningState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.error, size: 60.0,),
          SizedBox(height: 10.0,),
          Text('Keine Internetverbindung...\n', style: TextStyle(fontSize: 18)),
          Text('Es werden nur lokal gespeicherte Events angezeigt.', style: TextStyle(fontSize: 18)),
          SizedBox(height: 10.0,),
          RaisedButton(
            color: _calendarDayColor,
            child: Text('Ok', style: TextStyle(fontSize: 18)),
            onPressed: () => BlocProvider.of<CalendarBloc>(context).add(LoadEventsOnlyOffline(DateTime(_selectedDate.year, _selectedDate.month, 1))),
          )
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

  @override
  Widget build(BuildContext context) {
    final calendarBloc = BlocProvider.of<CalendarBloc>(context);
    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14.0, 14.0, 14.0, 0.0 ),
        child: BlocBuilder<CalendarBloc, CalendarState>(
          bloc: calendarBloc,
          builder: (BuildContext context, CalendarState state) {
            if(state is CalendarEventsLoading) {
              return _buildCalendarLoadingState();
            } else if(state is CalendarEventsLoaded) {
              return _buildCalendarEventsLoadedState(state);
            } else if(state is NoInternetConnection) {
              return _buildOfflineWarningState();
            }
            return _buildDefaultErrorState();
          }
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
    return events.length == 0 ?
    // no search results
    Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.search, size: 60.0,),
          SizedBox(height: 10.0,),
          Text('Leider keine Veranstaltung mit dem Namen \'$query\' gefunden...', style: TextStyle(fontSize: 18), textAlign: TextAlign.center,),
        ],
      ),
    )
    // list of search results
    : ListView.separated(
      itemCount: events.length,
      itemBuilder: (context, index) {
        var event = events[index];
        return ListTile(
          isThreeLine: true,
          title: Text(event.name),
          subtitle: Text(DateFormat.yMMMEd("de_DE").format(event.startTime).toString() + '\n' + (event.isAllDay ? 'ganztägig' : '${DateFormat.jm("de_DE").format(event.startTime).toString()} - ${DateFormat.jm("de_DE").format(event.endTime).toString()} Uhr')),
          onTap: () => Navigator.pushNamed(context, EventDetailScreen.routeName, arguments: event),
        );
      },
      separatorBuilder: (context, index) {
        return Divider(color: Colors.black45,);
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
    final calendarBloc = BlocProvider.of<CalendarBloc>(context);
    calendarBloc.add(SearchEvents(query));
    return Padding(
      padding: const EdgeInsets.fromLTRB(14.0, 14.0, 14.0, 0.0 ),
      child: BlocBuilder<CalendarBloc, CalendarState>(
          bloc: calendarBloc,
          builder: (BuildContext context, CalendarState state) {
            if(state is CalendarEventsSearching) {
              return _buildCalendarSearchingState();
            } else if(state is CalendarEventsSeachResults) {
              return _buildCalendarEventsSearchResultsState(state.getResults);
            } else if(state is CalendarEventsLoadingError) {
              return _buildDefaultErrorState();
            }
            return Container();
          }
      ),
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
    final ThemeData theme = Theme.of(context).copyWith(textTheme: newTextTheme, inputDecorationTheme: InputDecorationTheme(hintStyle: Theme.of(context).textTheme.title.copyWith(color: Colors.white70)));
    assert(theme != null);
    return theme;
  }
}