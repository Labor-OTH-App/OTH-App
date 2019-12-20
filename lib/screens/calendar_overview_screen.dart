import 'package:flutter/material.dart';
import 'package:oth_app/models/event.dart';
import 'package:oth_app/providers/event_provider.dart';
import 'package:oth_app/screens/event_detail_screen.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarOverviewScreen extends StatefulWidget {
  static const routeName = '/calendar-overview';

  @override
  _CalendarOverviewScreenState createState() => _CalendarOverviewScreenState();
}

class _CalendarOverviewScreenState extends State<CalendarOverviewScreen> with TickerProviderStateMixin {

  var _isExpanded = false;
  CalendarController _calendarController;
  final _months = ['JANUAR', 'FEBRUAR', 'MÄRZ', 'APRIL', 'MAI', 'JUNI', 'JULI', 'AUGUST', 'SEPTEMBER', 'OKTOBER', 'NOVEMBER', 'DEZEMBER'];
  final _days = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'];
  var _selectedMonth;
  DateTime _selectedDate;
  Map<DateTime, List> _events = Map();
  ScrollController _scrollController;
  final double _listTileHeight = 45.0;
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
      title: Center(child: Text('KALENDER')),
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
      padding: EdgeInsets.only(bottom: _isExpanded ? 0.0 : 8.0),
      child: Card(
        color: Colors.black,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8))
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            IconButton(
              icon: Icon(Icons.arrow_back_ios, color: Colors.white,),
              color: Colors.black,
              onPressed: () {
                _calendarController.setSelectedDay(DateTime(_selectedDate.month == 1 ? _selectedDate.year - 1 : _selectedDate.year, _selectedDate.month == 1 ? 12 : _selectedDate.month - 1, 1, 12));
              },
            ),
            InkWell(
              child: Text(_selectedMonth + ' ' + _selectedDate.year.toString(), style: TextStyle(color: Colors.white, letterSpacing: 1.5, fontSize: 18),),
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
                print('Month pressed');
              },
            ),
            IconButton(
              icon: Icon(Icons.arrow_forward_ios, color: Colors.white,),
              color: Colors.black,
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
    final DateTime selectDate = DateTime(first.year, first.month, first.day, 12);
    _calendarController.setSelectedDay(selectDate);
    _selectedDate = selectDate;
    setState(() {
      _selectedMonth = _months[selectDate.month - 1];
    });
    _scrollController.animateTo(0.0, duration: Duration(seconds: 1), curve: Curves.ease);
  }

  Widget _buildEventsMarker(DateTime date, List events) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _calendarController.isSelected(date)
            ? Color.fromRGBO(79, 79, 79, 1)
            : _calendarController.isToday(date) ? Color.fromRGBO(79, 79, 79, 1) : Color.fromRGBO(140, 140, 140, 1),
      ),
      width: 16.0,
      height: 16.0,
      child: Center(
        child: Text(
          '${events.length}',
          style: TextStyle().copyWith(
            color: Colors.white,
            fontSize: 12.0,
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: TableCalendar(
            locale: 'de_DE',
            calendarStyle: CalendarStyle(
              selectedColor: Color.fromRGBO(79, 79, 79, 1),
              markersColor: Color.fromRGBO(79, 79, 79, 1),
              markersMaxAmount: 1,
              markersPositionTop: -24,
              markersPositionRight: 1,
              outsideDaysVisible: false,
              todayColor: Color.fromRGBO(196, 196, 196, 1),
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
              // TODO: scroll to specific day
//                        List<DateTime> dates = _scrollOffsets.keys.toList();
//                        DateTime key;
//                        for(int i = 0; i < dates.length; i++) {
//                          if(date.day == dates[i].day && date.month == dates[i].month && date.year == dates[i].year)
//                            key = dates[i];
//                        }
//                        if(_scrollOffsets[key] != null)
//                          _scrollController.animateTo(_scrollOffsets[key], duration: Duration(milliseconds: 1), curve: Curves.ease);
            },
            builders: CalendarBuilders(
              dayBuilder: (context, date, _) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    height: 42,
                    width: 42,
                    child: Card(
                      color: Color.fromRGBO(196, 196, 196, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: Align(
                          alignment: Alignment.center,
                          child: Text(date.day.toString(),
                            style: TextStyle(fontSize: 14),)
                      ),
                    ),
                  ),
                );
              },
              selectedDayBuilder: (context, date, _) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5.0, right: 2),
                  child: Container(
                    height: 36,
                    width: 36,
                    decoration: BoxDecoration(
                        color: Color.fromRGBO(100, 100, 100, 1),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: Color.fromRGBO(79, 79, 79, 1),
                            width: 2.0
                        )
                    ),
                    child: Align(
                        alignment: Alignment.center,
                        child: Text(date.day.toString(),
                          style: TextStyle(fontSize: 14),)
                    ),
                  ),
                );
              },
              dowWeekendBuilder: (context, day) {
                return Center(child: Text(day, style: TextStyle(color: Color.fromRGBO(80, 80, 80, 1), fontWeight: FontWeight.w500),));
              },
              dowWeekdayBuilder: (context, day) {
                return Center(child: Text(day, style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),));
              },
              markersBuilder: (context, date, events, holidays) {
                final children = <Widget>[];
                if (events.isNotEmpty) {
                  children.add(
                    Positioned(
                      right: 1,
                      bottom: 1,
                      child: _buildEventsMarker(date, events),
                    ),
                  );
                }
                return children;
              },
              todayDayBuilder: (context, date, _) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 5.0, right: 2),
                  child: Container(
                    height: 36,
                    width: 36,
                    decoration: BoxDecoration(
                        color: Color.fromRGBO(196, 196, 196, 1),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: Color.fromRGBO(79, 79, 79, 1),
                            width: 2.0
                        )
                    ),
                    child: Align(
                        alignment: Alignment.center,
                        child: Text(date.day.toString(),
                          style: TextStyle(fontSize: 14),)
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSingleEventBlock(DateTime day, List<Event> eventsOfDay) {
    return Stack(
      children: <Widget>[
        // Card with events of day
        Padding(
          padding: const EdgeInsets.only(top: 8.0, left: 2.0),
          child: Card(
            elevation: 8.0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                  Radius.circular(8)),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 28.0, bottom: 8.0),
              child: Column(
                children: eventsOfDay.map((event) {
                  return Container(
                    height: _listTileHeight,
                    child: ListTile(
                      title: Text(event.name),
                      leading: Icon(Icons.event),
                      trailing: IconButton(
                        icon: Icon(Icons.more_horiz),
                        onPressed: () {
                          // TODO: handle tap
                          print('more options pressed');
                        },
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, EventDetailScreen.routeName, arguments: event);
                        // TODO: handle tap
                        print(event.name + ' tapped');
                      },
                    ),
                  );
                }).toList(),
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
              color: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                    Radius.circular(8)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 42, vertical: 6),
                child: Text(_days[day.weekday - 1],
                  style: TextStyle(fontSize: 16,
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
            color: Color.fromRGBO(196, 196, 196, 1),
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
    List<Widget> eventList = [];
    List<DateTime> eventKeys = events.keys.toList();
    for(int i = 0; i < eventKeys.length; i++) {
      DateTime day = eventKeys[i];
      eventList.add(
          _buildSingleEventBlock(day, events[day])
      );
    }
    return ListView(
      controller: _scrollController,
      children: eventList,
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
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: <Widget>[
                    // Calendar title
                    _buildCalendarTitle(),
                    // Calendar
                    _isExpanded ? _buildCalendar() : Container(),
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
