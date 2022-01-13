import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:oth_app/helpers/notifications_helper.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

class Calendar extends StatefulWidget {
  final ScrollToOffsetCallback scrollToOffset;
  final Function(DateTime) selectedDateCallback;

  const Calendar(
      {Key key,
      @required this.scrollToOffset,
      @required this.selectedDateCallback})
      : super(key: key);

  @override
  _CalendarState createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  final _months = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember'
  ];
  final _calendarDayColor = const Color.fromRGBO(196, 196, 196, 1);
  final _calendarTodaySelectedDayColor = const Color.fromRGBO(80, 80, 80, 1);

  var _calendarVisible = false;
  String _selectedMonth;
  DateTime _selectedDate;
  CalendarController _calendarController;
  List<PendingNotificationRequest> activeNotifications;
  List<DateTime> notificationDate;

  @override
  void initState() {
    notificationDate = [];
    _getNotificationDates();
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
      await Future.delayed(const Duration(milliseconds: 800));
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
    if (loadedState != null && await _checkCalendarDemoDisabled()) {
      setState(() {
        _calendarVisible = loadedState;
      });
    }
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

  Widget _buildCalendarTitleArrow(IconData arrow, String tooltip) {
    return IconButton(
      icon: Icon(
        arrow,
        color: Colors.white,
      ),
      iconSize: 18.0,
      tooltip: tooltip,
      color: Theme.of(context).primaryColor,
      onPressed: () {
        // get new date depending on the direction
        DateTime newDate = arrow == Icons.arrow_back_ios
            ? DateTime(
            _selectedDate.month == 1
                ? _selectedDate.year - 1
                : _selectedDate.year,
            _selectedDate.month == 1 ? 12 : _selectedDate.month - 1,
            1,
            12)
            : DateTime(
            _selectedDate.month == 12
                ? _selectedDate.year + 1
                : _selectedDate.year,
            _selectedDate.month == 12 ? 1 : _selectedDate.month + 1,
            1,
            12);

        _calendarController.setSelectedDay(newDate);
        widget.selectedDateCallback(newDate);
      },
    );
  }

  Widget _buildCalendarTitleText() {
    return Expanded(
      child: TextButton(
        child: Text(
          _selectedMonth + ' ' + _selectedDate.year.toString(),
          style: const TextStyle(
              color: Colors.white,
              letterSpacing: 1.5,
              fontSize: 16,
              fontWeight: FontWeight.normal),
        ),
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
      padding: const EdgeInsets.only(left: 4.0, right: 4.0),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: const BorderRadius.all(Radius.circular(8))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _buildCalendarTitleArrow(
                Icons.arrow_back_ios, "Einen Monat zurück"),
            _buildCalendarTitleText(),
            _buildCalendarTitleArrow(
                Icons.arrow_forward_ios, "Einen Monat vorwärts"),
          ],
        ),
      ),
    );
  }

  void _handleHorizontalSwipeInCalendar(DateTime first, DateTime last, CalendarFormat format) {
    _selectedDate = DateTime(first.year, first.month, first.day, 12);
    widget.selectedDateCallback(_selectedDate);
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
        child: Text(
          day,
          style: TextStyle(color: color, fontWeight: FontWeight.w500),
        ));
  }

  Widget _buildCalendarDayCircle(int day, Color color, bool border) {
    return Padding(
      padding: EdgeInsets.all(border ? 3.5 : 4.0),
        child: Stack(children: <Widget>[
          Container(
            decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(30),
                border: border
                    ? Border.all(
                    color: _calendarTodaySelectedDayColor, width: 2.0)
                    : const Border()),
            child: Align(
                alignment: Alignment.center,
                child: Text(
                  day.toString(),
                  semanticsLabel: "Tag " + day.toString(),
                  style: TextStyle(
                      fontSize: 14,
                      color: color == _calendarTodaySelectedDayColor
                          ? Colors.white
                          : Colors.black),
                )),
          ),
          _buildNotificationIcon(day, color, border)
        ]

        ));
  }

  void _onDaySelected(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
    widget.selectedDateCallback(_selectedDate);
    widget.scrollToOffset();
  }

  Widget _buildCalendar() {
    return AnimatedCrossFade(
      crossFadeState: _calendarVisible
          ? CrossFadeState.showSecond
          : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
      firstChild: Container(),
      secondChild: Card(
        elevation: 4,
        child: Padding(
          // large padding so it looks like it is placed underneath the title without cutting anything
          padding: const EdgeInsets.only(top: 53.0),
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
            onDaySelected:
                (DateTime date, List<dynamic> list, List<dynamic> list2) =>
                _onDaySelected(date),
            builders: CalendarBuilders(
              dayBuilder: (context, date, _) =>
                  _buildCalendarDayCircle(date.day, _calendarDayColor, false),
              selectedDayBuilder: (context, date, _) => _buildCalendarDayCircle(
                  date.day, _calendarTodaySelectedDayColor, true),
              todayDayBuilder: (context, date, _) =>
                  _buildCalendarDayCircle(date.day, _calendarDayColor, true),
              dowWeekendBuilder: (context, day) => _buildCalendarWeekdayText(
                  context, day, _calendarTodaySelectedDayColor),
              dowWeekdayBuilder: (context, day) => _buildCalendarWeekdayText(
                  context, day, Theme.of(context).primaryColor),
              markersBuilder: (context, date, events, holidays) {
                return [];
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarWidget() {
    return Stack(
      children: <Widget>[
        // Calendar
        _buildCalendar(),
        // Calendar title
        _buildCalendarTitle(),
      ],
    );
  }

  Future<void> _getPendingNotifications() async {
    activeNotifications =
    await flutterLocalNotificationsPlugin.pendingNotificationRequests();
    //return;
  }

  void _getNotificationDates() async {
    await _getPendingNotifications().whenComplete(() =>
        activeNotifications.forEach((element) {
          Map<String, dynamic> jsonPayload = json.decode(element.payload);
          notificationDate.add(
              (Event.fromJson(jsonPayload["event"])).startTime);
        }));
    setState(() {});
  }

  Widget _buildNotificationIcon(int day, Color color, bool border) {
    Widget bd = const Positioned();
    bool check = false;
    for (var element in notificationDate) {
      if (element.month == _getMonthNumber(_selectedMonth) &&
          element.day == day && check == false) {
        check = true;
        bd = Positioned(
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  //borderRadius: BorderRadius.circular(10),
                  color: Colors.deepOrange),
              constraints: const BoxConstraints(
                minWidth: 15,
                minHeight: 15,
              ),
              child: const Align(
                alignment: Alignment.center,
              ),
              // textAlign: TextAlign.center,
            ));
      }
    }

    if (check == false) {
      bd = Positioned(child: Container());
    }

    return bd;
  }

  int _getMonthNumber(String month) {
    switch (month) {
      case 'Januar':
        return 1;
        break;
      case 'Februar':
        return 2;
        break;
      case 'März':
        return 3;
        break;
      case 'April':
        return 4;
        break;
      case 'Mai':
        return 5;
        break;
      case 'Juni':
        return 6;
        break;
      case 'Juli':
        return 7;
        break;
      case 'August':
        return 8;
        break;
      case 'September':
        return 9;
        break;
      case 'Oktober':
        return 10;
        break;
      case 'November':
        return 11;
        break;
      case 'Dezember':
        return 12;
        break;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _saveCalendarVisibleState,
      child: _buildCalendarWidget(),
    );
  }
}

typedef ScrollToOffsetCallback = void Function([double]);
