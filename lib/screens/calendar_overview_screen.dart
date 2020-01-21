import 'package:flutter/material.dart';
import 'package:oth_app/models/event.dart';
import 'package:oth_app/providers/event_provider.dart';
import 'package:oth_app/widgets/event_list_tile.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarOverviewScreen extends StatefulWidget {
  static const routeName = '/calendar-overview';

  @override
  _CalendarOverviewScreenState createState() => _CalendarOverviewScreenState();
}

class _CalendarOverviewScreenState extends State<CalendarOverviewScreen> {

  final _months = ['JANUAR', 'FEBRUAR', 'MÄRZ', 'APRIL', 'MAI', 'JUNI', 'JULI', 'AUGUST', 'SEPTEMBER', 'OKTOBER', 'NOVEMBER', 'DEZEMBER'];
  final _days = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'];
  final _calendarDayColor = Color.fromRGBO(196, 196, 196, 1);
  final _calendarTodaySelectedDayColor = Color.fromRGBO(80, 80, 80, 1);
  final _secondEventTileColor = Color.fromRGBO(224, 224, 224, 1);

  var _calendarVisible = true;
  var _selectedMonth;
  DateTime _selectedDate;
  CalendarController _calendarController;
  ScrollController _scrollController;
  Map<DateTime, List> _events = Map();
  Map<DateTime, double> _scrollOffsets = Map();

  @override
  void initState() {
    super.initState();
    _calendarController = CalendarController();
    _selectedDate = DateTime.now();
    _selectedMonth = _months[_selectedDate.month - 1];
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _calendarController.dispose();
    super.dispose();
  }

  Widget _buildAppBar() {
    return AppBar(
      title: const Center(child: Text('KALENDER')),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: 'Suche für die Veranstaltungen',
          onPressed: () {
            // TODO: open filter popup
            print('search pressed');
          },
        ),
        IconButton(
          icon: const Icon(Icons.filter_list),
          tooltip: 'Filter für die Veranstaltungen',
          onPressed: () {
            // TODO: open filter popup
            print('filter pressed');
          },
        )
      ],
    );
  }

  Widget _buildCalendarTitle() {
    return Padding(
      padding: EdgeInsets.only(bottom: _calendarVisible ? 0.0 : 8.0),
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
                _calendarController.setSelectedDay(DateTime(_selectedDate.month == 1 ? _selectedDate.year - 1 : _selectedDate.year, _selectedDate.month == 1 ? 12 : _selectedDate.month - 1, 1, 12));
              },
            ),
            Expanded(
              child: FlatButton(
                child: Text(_selectedMonth + ' ' + _selectedDate.year.toString(), style: const TextStyle(color: Colors.white, letterSpacing: 1.5, fontSize: 18, fontWeight: FontWeight.normal),),
                onPressed: () {
                  setState(() {
                    _calendarVisible = !_calendarVisible;
                  });
                  print('Month pressed');
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, color: Colors.white,),
              color: Theme.of(context).primaryColor,
              onPressed: () {
                _calendarController.setSelectedDay(DateTime(_selectedDate.month == 12 ? _selectedDate.year + 1 : _selectedDate.year, _selectedDate.month == 12 ? 1 : _selectedDate.month + 1, 1, 12));
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleMonthChange(DateTime first, DateTime last, CalendarFormat format) {
    _selectedDate = DateTime(first.year, first.month, first.day, 12);
    // update selected day of calendar to the first of the month
    _calendarController.setSelectedDay(_selectedDate);
    // update calendar title to the right month
    setState(() {
      _selectedMonth = _months[_selectedDate.month - 1];
    });
    // scroll to the top of the events list
    _scrollController.animateTo(0.0, duration: const Duration(seconds: 1), curve: Curves.ease);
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

  Widget _buildCalendar() {
    return Visibility(
      maintainAnimation: true,
      maintainState: true,
      visible: _calendarVisible,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.only(top: 8.0),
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
              events: _events,
              onVisibleDaysChanged: _handleMonthChange,
              calendarController: _calendarController,
              initialSelectedDay: _selectedDate,
              onDaySelected: (DateTime date, List<dynamic> list) {
                _selectedDate = date;
                List<DateTime> dates = _scrollOffsets.keys.toList();
                DateTime key;
                for(int i = 0; i < dates.length; i++) {
                  if(date.day == dates[i].day && date.month == dates[i].month && date.year == dates[i].year)
                    key = dates[i];
                }
                if(_scrollOffsets[key] != null)
                  _scrollController.animateTo(_scrollOffsets[key], duration: const Duration(milliseconds: 10), curve: Curves.ease);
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
      ),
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
    return ListView.builder(
        controller: _scrollController,
        itemCount: events.length,
        itemBuilder: (ctx, index) {
          return _buildSingleEventBlock(entries[index].key, entries[index].value);
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    var eventProvider = Provider.of<EventProvider>(context);
    return FutureBuilder(
        future: eventProvider.loadEventsOfMonth(_selectedDate.month, _selectedDate.year),
        builder: (ctx, snapshot) {
          if(snapshot.hasData) {
            _events.addAll(eventProvider.events);
            _scrollOffsets.addAll(eventProvider.scrollingOffsets);
            return Scaffold(
              appBar: _buildAppBar(),
              body: Padding(
                padding: const EdgeInsets.fromLTRB(14.0, 14.0, 14.0, 0.0 ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: <Widget>[
                    // Calendar title
                    _buildCalendarTitle(),
                    // Calendar
                    _buildCalendar(),
                    // Events
                    Expanded(
                        child: _buildEventList(eventProvider.events)
                    )
                  ],
                ),
              ),
            );
          } else {
            return Center(
              child: CircularProgressIndicator(),
            );
          }
        }
    );
  }
}
