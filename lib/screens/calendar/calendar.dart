import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/calendar/calendar_state.dart';
import 'package:oth_app/blocs/events/events_bloc.dart';
import 'package:oth_app/blocs/events/events_event.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

class Calendar extends StatefulWidget {
  final ScrollToOffsetCallback scrollToOffset;
  final Function(DateTime) selectedDateCallback;

  Calendar({Key key, @required this.scrollToOffset, @required this.selectedDateCallback}) : super(key: key);

  @override
  _CalendarState createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {

  final _months = ['JANUAR', 'FEBRUAR', 'MÄRZ', 'APRIL', 'MAI', 'JUNI', 'JULI', 'AUGUST', 'SEPTEMBER', 'OKTOBER', 'NOVEMBER', 'DEZEMBER'];
  final _calendarDayColor = Color.fromRGBO(196, 196, 196, 1);
  final _calendarTodaySelectedDayColor = Color.fromRGBO(80, 80, 80, 1);

  var _calendarVisible = false;
  var _selectedMonth;
  DateTime _selectedDate;
  CalendarController _calendarController;

  @override
  void initState() {
    super.initState();
    _calendarController = CalendarController();
    DateTime now = DateTime.now();
    _selectedDate = DateTime.utc(now.year, now.month, now.day, 12);
    _selectedMonth = _months[_selectedDate.month - 1];
    _startCalendarDemo();
    _loadCalendarVisibleState();
  }

  @override
  void dispose() {
    _calendarController.dispose();
    super.dispose();
  }

  void _startCalendarDemo() async {
    if (!await _checkCalendarDemoDisabled()) {
      // delay
      await Future.delayed(Duration(milliseconds: 800));
      // begin slide down animation for calendar
      setState(() {
        _calendarVisible = true;
      });
    }
  }

  Future<bool> _saveCalendarVisibleState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('calendarExpanded', _calendarVisible);
    return true;
  }

  Future<void> _loadCalendarVisibleState() async {
    final prefs = await SharedPreferences.getInstance();
    bool loadedState = prefs.getBool('calendarExpanded');
    if(loadedState != null && await _checkCalendarDemoDisabled())
      _calendarVisible = loadedState;
  }

  Future<void> _disableCalendarDemo() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('disableDemo', true);
  }

  Future<bool> _checkCalendarDemoDisabled() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('disableDemo')) {
      return true;
    }
    return false;
  }

  Widget _buildCalendarTitleArrow(IconData arrow) {
    return IconButton(
      icon: Icon(arrow, color: Colors.white,),
      color: Theme.of(context).primaryColor,
      onPressed: () {
        // get new date depending on the direction
        DateTime newDate =
        arrow == Icons.arrow_back_ios ?
        DateTime(_selectedDate.month == 1 ? _selectedDate.year - 1 : _selectedDate.year,
            _selectedDate.month == 1 ? 12 : _selectedDate.month - 1, 1, 12) :
        DateTime(_selectedDate.month == 12 ? _selectedDate.year + 1 : _selectedDate.year,
            _selectedDate.month == 12 ? 1 : _selectedDate.month + 1, 1, 12);
        // trigger event
        BlocProvider.of<EventsBloc>(context).add(LoadEventsOnlyOffline(newDate));
        BlocProvider.of<CalendarBloc>(context).add(ChangeMonth());
        _calendarController.setSelectedDay(newDate);
      },
    );
  }

  Widget _buildCalendarTitleText() {
    return Expanded(
      child: FlatButton(
        child: Text(_selectedMonth + ' ' + _selectedDate.year.toString(), style: const TextStyle(color: Colors.white, letterSpacing: 1.5, fontSize: 18, fontWeight: FontWeight.normal),),
        onPressed: () {
          setState(() {
            _calendarVisible = !_calendarVisible;
          });
          _disableCalendarDemo();
        },
      ),
    );
  }

  Widget _buildCalendarTitle() {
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
            _buildCalendarTitleArrow(Icons.arrow_back_ios),
            _buildCalendarTitleText(),
            _buildCalendarTitleArrow(Icons.arrow_forward_ios),
          ],
        ),
      ),
    );
  }

  void _handleHorizontalSwipeInCalendar(DateTime first, DateTime last, CalendarFormat format) {
    _selectedDate = DateTime(first.year, first.month, first.day, 12);
    widget.selectedDateCallback(_selectedDate);
    BlocProvider.of<EventsBloc>(context).add(LoadEventsOnlyOffline(first));
    BlocProvider.of<CalendarBloc>(context).add(ChangeMonth());
    // update selected day of calendar to the first of the month
    _calendarController.setSelectedDay(_selectedDate);
    // update calendar title to the right month
    setState(() {
      _selectedMonth = _months[_selectedDate.month - 1];
    });
    // scroll to the top of the events list
    widget.scrollToOffset(0.0);
  }

  Widget _buildCalendarWeekdayText(BuildContext context, String day, Color color) {
    return Center(
        child: Text(day, style: TextStyle(color: color, fontWeight: FontWeight.w500),)
    );
  }

  Widget _buildCalendarDayCircle(int day, Color color, bool border){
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

  void _onDaySelected(DateTime date, Map<DateTime, double> scrollingOffsets) {
    setState(() {
      _selectedDate = date;
    });
    widget.selectedDateCallback(_selectedDate);
    if (scrollingOffsets != null && scrollingOffsets.length > 0) {
      DateTime temp;
      if(_selectedDate.day <= scrollingOffsets.keys.last.day) {
        for (int i = _selectedDate.day; i <=
            scrollingOffsets.keys.last.day; i++) {
          temp = DateTime.utc(_selectedDate.year, _selectedDate.month, i, 12);
          if (scrollingOffsets[temp] != null) {
            widget.scrollToOffset(scrollingOffsets[temp]);
            break;
          }
        }
      } else {
        for(int i = _selectedDate.day; i >= scrollingOffsets.keys.first.day; i--) {
          temp = DateTime.utc(_selectedDate.year, _selectedDate.month, i, 12);
          if (scrollingOffsets[temp] != null) {
            widget.scrollToOffset(scrollingOffsets[temp]);
            break;
          }
        }
      }
    }
  }

  Widget _buildCalendar({Map<DateTime, double> scrollingOffsets}) {
    return AnimatedCrossFade(
      crossFadeState: _calendarVisible ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: Duration(milliseconds: 300),
      firstChild: Container(),
      secondChild: Card(
        elevation: 4,
        child: Padding(
          // large padding so it looks like it is placed underneath the title without cutting anything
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
            onVisibleDaysChanged: _handleHorizontalSwipeInCalendar,
            calendarController: _calendarController,
            initialSelectedDay: _selectedDate,
            onDaySelected: (DateTime date, List<dynamic> list) => _onDaySelected(date, scrollingOffsets),
            builders: CalendarBuilders(
              dayBuilder: (context, date, _) => _buildCalendarDayCircle(date.day, _calendarDayColor, false),
              selectedDayBuilder: (context, date, _) => _buildCalendarDayCircle(date.day, _calendarTodaySelectedDayColor, true),
              todayDayBuilder: (context, date, _) => _buildCalendarDayCircle(date.day, _calendarDayColor, true),
              dowWeekendBuilder: (context, day) => _buildCalendarWeekdayText(context, day, _calendarTodaySelectedDayColor),
              dowWeekdayBuilder: (context, day) => _buildCalendarWeekdayText(context, day, Theme.of(context).primaryColor),
              markersBuilder: (context, date, events, holidays) {
                return [];
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarWidget({Map<DateTime, double> scrollingOffsets}) {
    return Stack(
      children: <Widget>[
        // Calendar
        scrollingOffsets != null ? _buildCalendar(scrollingOffsets: scrollingOffsets) : _buildCalendar(),
        // Calendar title
        _buildCalendarTitle(),
      ],
    );
  }

  Widget _buildCalendarOffsetsLoadedState(Map<DateTime, double> scrollingOffsets) {
    return _buildCalendarWidget(scrollingOffsets: scrollingOffsets);
  }

  Widget _buildCalendarOffsetsLoadingState() {
    return _buildCalendarWidget();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _saveCalendarVisibleState,
      child: BlocBuilder<CalendarBloc, CalendarState>(
        bloc: BlocProvider.of<CalendarBloc>(context),
        builder: (BuildContext context, CalendarState state) {
          if(state is CalendarOffsetsLoaded)
            return _buildCalendarOffsetsLoadedState(state.getScrollingOffsets);
          return _buildCalendarOffsetsLoadingState();
        },
      ),
    );
  }
}

typedef ScrollToOffsetCallback = void Function(double offset);
