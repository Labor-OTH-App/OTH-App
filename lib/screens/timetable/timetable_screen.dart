import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class TimetableScreen extends StatefulWidget {
  static const routeName = '/timetable-screen';

  @override
  _TimetableScreenState createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {

  static const DAYS = ["M", "D", "M", "D", "F", "S"];
  static const TIME_SLOT_HEIGHT = 80.0;
  static const BREAK_SLOT_HEIGHT = 8.0;
  double _timeSlotWidth;
  PageController _pageViewController;
  DateTime _today;
  DateTime _startDateOfWeek;

  @override
  void initState() {
    super.initState();
    _pageViewController = PageController();
    _today = DateTime.now();
    _setStartDateOfWeek();
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timeSlotWidth = (MediaQuery.of(context).size.width - 16) / 7;
  }

  void _setStartDateOfWeek() {
    int weekday = _today.weekday;
    if(weekday == 1) {
      _startDateOfWeek = _today;
    } else if(weekday == 7) {
      _startDateOfWeek = _today.add(Duration(days: 1));
    } else {
      _startDateOfWeek = _today.subtract(Duration(days: weekday - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
        child: PageView.builder(
          controller: _pageViewController,
          itemBuilder: _buildTimetablePage,
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      title: const Center(child: Text('Stundenplan')),
    );
  }

  Widget _buildTimetablePage(BuildContext context, int index) {
    return Column(
      children: [
        _getDays(),
        _getTimetableForDays(),
      ],
    );
  }

  Widget _getDays() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: const BorderRadius.all(Radius.circular(8))
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24.0, 8.0, 8.0, 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _getTextForDay(),
        ),
      ),
    );
  }

  List<Widget> _getTextForDay() {
    return List.generate(6, (index) {
      return Column(
        children: [
          Text(DAYS[index], style: TextStyle(color: Colors.white)),
          Text(_startDateOfWeek.add(Duration(days: index)).day.toString(), style: TextStyle(color: Colors.white))
        ],
      );
    });
  }

  Widget _getTimetableForDays() {
    return Expanded(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: 13,
        itemBuilder: _buildLectures,
      ),
    );
  }

  Widget _buildLectures(BuildContext context, int index) {
    if(index % 2 != 0) {
      return Container(
        height: BREAK_SLOT_HEIGHT,
        color: Colors.white,
      );
    } else {
      return SizedBox(
        height: TIME_SLOT_HEIGHT,
        child: Row(
          children: _getTimeSlots(index),
        ),
      );
    }
  }

  List<Widget> _getTimeSlots(int index) {
    List<Widget> slots = [];
    slots.add(_getLectureTime(index));
    slots.addAll(List.generate(6, (index) {
      return Container(
        width: _timeSlotWidth,
        color: index % 2 == 0 ? Color.fromRGBO(224, 224, 224, 1) : Color.fromRGBO(242, 242, 242, 1),
      );
    }));
    return slots;
  }

  Widget _getLectureTime(int index) {
    String startTime = "";
    String endTime = "";
    switch(index) {
      case 0:
        startTime = "8:15";
        endTime = "9:45";
        break;
      case 2:
        startTime = "10:00";
        endTime = "11:30";
        break;
      case 4:
        startTime = "11:45";
        endTime = "13:15";
        break;
      case 6:
        startTime = "13:30";
        endTime = "15:00";
        break;
      case 8:
        startTime = "15:15";
        endTime = "16:45";
        break;
      case 10:
        startTime = "17:00";
        endTime = "18:30";
        break;
      case 12:
        startTime = "18:45";
        endTime = "20:15";
        break;
    }
    return Container(
      width: _timeSlotWidth,
      color: Color.fromRGBO(242, 242, 242, 1),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(startTime),
            Text(endTime),
          ],
        ),
      ),
    );
  }
}