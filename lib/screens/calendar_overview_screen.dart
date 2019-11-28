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

  @override
  void initState() {
    super.initState();
    _calendarController = CalendarController();
    _selectedDate = DateTime.now();
    _selectedMonth = _months[_selectedDate.month - 1];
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
        onVisibleDaysChanged: _handleMonthChange,
        calendarController: _calendarController,
        initialSelectedDay: _selectedDate,
        onDaySelected: (DateTime date, List<dynamic> list) {
          _selectedDate = date;
        },
      );
      setState(() {
        _isExpanded = true;
      });
    }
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
        SliverList(
          delegate: SliverChildListDelegate([
            ListTile(leading: Icon(Icons.local_bar), title: Text("Party"),),
            ListTile(leading: Icon(Icons.info), title: Text("Informationsveranstaltung")),
            ListTile(leading: Icon(Icons.euro_symbol), title: Text("Finanzierungshilfe")),
            ListTile(leading: Icon(Icons.audiotrack), title: Text("Musik")),
            ListTile(leading: Icon(Icons.child_friendly), title: Text("Kinderbetreuung")),
            ListTile(leading: Icon(Icons.chat), title: Text("Austausch")),
            ListTile(leading: Icon(Icons.local_bar), title: Text("Party"),),
            ListTile(leading: Icon(Icons.info), title: Text("Informationsveranstaltung")),
            ListTile(leading: Icon(Icons.euro_symbol), title: Text("Finanzierungshilfe")),
            ListTile(leading: Icon(Icons.audiotrack), title: Text("Musik")),
            ListTile(leading: Icon(Icons.child_friendly), title: Text("Kinderbetreuung")),
            ListTile(leading: Icon(Icons.chat), title: Text("Austausch")),
            ListTile(leading: Icon(Icons.local_bar), title: Text("Party"),),
            ListTile(leading: Icon(Icons.info), title: Text("Informationsveranstaltung")),
            ListTile(leading: Icon(Icons.euro_symbol), title: Text("Finanzierungshilfe")),
            ListTile(leading: Icon(Icons.audiotrack), title: Text("Musik")),
            ListTile(leading: Icon(Icons.child_friendly), title: Text("Kinderbetreuung")),
            ListTile(leading: Icon(Icons.chat), title: Text("Austausch")),
            ListTile(leading: Icon(Icons.local_bar), title: Text("Party"),),
            ListTile(leading: Icon(Icons.info), title: Text("Informationsveranstaltung")),
            ListTile(leading: Icon(Icons.euro_symbol), title: Text("Finanzierungshilfe")),
            ListTile(leading: Icon(Icons.audiotrack), title: Text("Musik")),
            ListTile(leading: Icon(Icons.child_friendly), title: Text("Kinderbetreuung")),
            ListTile(leading: Icon(Icons.chat), title: Text("Austausch")),
          ]),
        )
      ],
    );
  }
}
