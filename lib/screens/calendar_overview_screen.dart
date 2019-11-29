import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarOverviewScreen extends StatefulWidget {
  static const routeName = '/calendar-overview';

  @override
  _CalendarOverviewScreenState createState() => _CalendarOverviewScreenState();
}

class _CalendarOverviewScreenState extends State<CalendarOverviewScreen> {

  var _isExpanded = false;
  CalendarController _calendarController;
  final _months = ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'];
  var _selectedMonth;
  TableCalendar _calendar;
  DateTime _selectedDate;
  Map<DateTime, List> _events;
  List _selectedEvents;

  @override
  void initState() {
    super.initState();
    _calendarController = CalendarController();
    _selectedDate = DateTime.now();
    _selectedMonth = _months[_selectedDate.month - 1];
    _events = {
      _selectedDate.subtract(Duration(days: 30)): ['Event A0', 'Event B0', 'Event C0'],
      _selectedDate.subtract(Duration(days: 27)): ['Event A1'],
      _selectedDate.subtract(Duration(days: 20)): ['Event A2', 'Event B2', 'Event C2', 'Event D2'],
      _selectedDate.subtract(Duration(days: 16)): ['Event A3', 'Event B3'],
      _selectedDate.subtract(Duration(days: 10)): ['Event A4', 'Event B4', 'Event C4'],
      _selectedDate.subtract(Duration(days: 4)): ['Event A5', 'Event B5', 'Event C5'],
      _selectedDate.subtract(Duration(days: 2)): ['Event A6', 'Event B6'],
      _selectedDate: ['Event A7', 'Event B7', 'Event C7', 'Event D7', 'Event E7', 'Event F7', 'Event G7', 'Event H7', 'Event I7'],
      _selectedDate.add(Duration(days: 1)): ['Event A8', 'Event B8', 'Event C8', 'Event D8'],
      _selectedDate.add(Duration(days: 3)): Set.from(['Event A9', 'Event A9', 'Event B9']).toList(),
      _selectedDate.add(Duration(days: 7)): ['Event A10', 'Event B10', 'Event C10'],
      _selectedDate.add(Duration(days: 11)): ['Event A11', 'Event B11'],
      _selectedDate.add(Duration(days: 17)): ['Event A12', 'Event B12', 'Event C12', 'Event D12'],
      _selectedDate.add(Duration(days: 22)): ['Event A13', 'Event B13'],
      _selectedDate.add(Duration(days: 26)): ['Event A14', 'Event B14', 'Event C14'],
    };
    _selectedEvents = _events[_selectedDate] ?? [];
  }

  void _handleMonthChange(DateTime first, DateTime last, CalendarFormat format) {
    final _currentMonth = _selectedDate.month;
    if(_currentMonth == first.month || (_currentMonth - first.month) > 1 || (first.month - _currentMonth) == 10) {
      var selectDate;
      switch(first.month) {
        case 1:
          selectDate = DateTime(first.year, 2, 1);
          break;
        case 2:
          selectDate = DateTime(first.year, 3, 1);
          break;
        case 3:
          selectDate = DateTime(first.year, 4, 1);
          break;
        case 4:
          selectDate = DateTime(first.year, 5, 1);
          break;
        case 5:
          selectDate = DateTime(first.year, 6, 1);
          break;
        case 6:
          selectDate = DateTime(first.year, 7, 1);
          break;
        case 7:
          selectDate = DateTime(first.year, 8, 1);
          break;
        case 8:
          selectDate = DateTime(first.year, 9, 1);
          break;
        case 9:
          selectDate = DateTime(first.year, 10, 1);
          break;
        case 10:
          selectDate = DateTime(first.year, 11, 1);
          break;
        case 11:
          selectDate = DateTime(first.year, 12, 1);
          break;
        case 12:
          selectDate = DateTime(first.year + 1, 1, 1);
          break;
      }
      _calendarController.setSelectedDay(selectDate);
      _selectedDate = selectDate;
      setState(() {
        _selectedMonth = _months[selectDate.month - 1];
      });
    } else {
      _selectedDate = first;
      _calendarController.setSelectedDay(first);
      setState(() {
        _selectedMonth = _months[first.month - 1];
      });
    }
  }

  void _openCalendar() {
    if(_isExpanded) {
      setState(() {
        _isExpanded = false;
      });
    } else {
      _calendar = TableCalendar(
        availableGestures: AvailableGestures.horizontalSwipe,
        headerVisible: false,
        events: _events,
        onVisibleDaysChanged: _handleMonthChange,
        calendarController: _calendarController,
        initialSelectedDay: _selectedDate,
        onDaySelected: (DateTime date, List<dynamic> list) {
          _selectedDate = date;
          setState(() {
            _selectedEvents = list;
          });
        },
      );
      setState(() {
        _isExpanded = true;
      });
    }
  }

  Widget _buildEvents() {
    return SliverList(
      delegate: SliverChildListDelegate(
        _selectedEvents.map((event) {
          return ListTile(
            title: Text(event.toString()),
            leading: Icon(Icons.event),
          );
        }).toList()
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar(
          title: InkWell(
            onTap: _openCalendar,
            child: Row(
              children: <Widget>[
                Text(_selectedMonth + ' ' + _selectedDate.year.toString()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10.0, 5.0, 0.0, 0.0),
                  child: _isExpanded ? Icon(Icons.keyboard_arrow_up) : Icon(Icons.keyboard_arrow_down),
                )
              ],
            ),
          ),
          bottom: PreferredSize(
            child: _isExpanded ?
            _calendar : Container(),
            preferredSize: _isExpanded ? Size.fromHeight(275) : Size.fromHeight(0),
          ),
          pinned: true,
          floating: false,
          snap: false,
          expandedHeight: _isExpanded ? 321 : 0,
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Suche für die Veranstaltungen',
              onPressed: () {

              },
            ),
            IconButton(
              icon: const Icon(Icons.filter_list),
              tooltip: 'Filter für die Veranstaltungen',
              onPressed: () {

              },
            )
          ],
        ),
        _buildEvents(),
      ],
    );
  }
}
