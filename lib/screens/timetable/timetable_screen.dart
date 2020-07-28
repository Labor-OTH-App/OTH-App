import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/screens/timetable/subjects_overview_screen.dart';
import 'package:oth_app/screens/timetable/timetable_occurrence_screen.dart';

class TimetableScreen extends StatefulWidget {
  static const routeName = '/timetable-screen';

  @override
  _TimetableScreenState createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {

  static const DAYS = ["M", "D", "M", "D", "F", "S"];
  static const MONTHS = ['JANUAR', 'FEBRUAR', 'MÄRZ', 'APRIL', 'MAI', 'JUNI', 'JULI', 'AUGUST', 'SEPTEMBER', 'OKTOBER', 'NOVEMBER', 'DEZEMBER'];
  static const START_TIMES = ["8:15", "10:00", "11:45", "13:30", "15:15", "17:00", "18:45"];
  static const END_TIMES = ["9:45", "11:30", "13:15", "15:00", "16:45", "18:30", "20:15"];
  static const TIME_SLOT_HEIGHT = 80.0;
  static const BREAK_SLOT_HEIGHT = 4.0;
  static const TITLE_FONT_SIZE = 18.0;
  static const LIGHTER_COLOR = Color.fromRGBO(242, 242, 242, 1);
  static const DARKER_COLOR = Color.fromRGBO(224, 224, 224, 1);
  double _timeSlotWidth;
  PageController _pageViewController;
  DateTime _today;
  DateTime _startDateOfWeek;
  String _currentMonth;
  List<Subject> _subjects;

  @override
  void initState() {
    super.initState();
    _pageViewController = PageController();
    _today = DateTime.now();
    _setStartDateOfWeek();
    _currentMonth = MONTHS[_startDateOfWeek.month - 1];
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

  void _openAddingSubjectScreen() {
    Navigator.of(context).pushNamed(SubjectsOverviewScreen.routeName);
  }
  
  void _openPreviousPage() {
    _pageViewController.animateToPage(
      (_pageViewController.page - 1).toInt(),
      duration: Duration(milliseconds: 300),
      curve: Curves.ease,);
  }

  void _openNextPage() {
    _pageViewController.animateToPage(
      (_pageViewController.page + 1).toInt(),
      duration: Duration(milliseconds: 300),
      curve: Curves.ease,);
  }

  void _onPageChanged(int page) {
    if(page > _pageViewController.page) {
      setState(() {
        _startDateOfWeek = _startDateOfWeek.add(Duration(days: 7));
      });
    } else {
      setState(() {
        _startDateOfWeek = _startDateOfWeek.subtract(Duration(days: 7));
      });
    }
    if(_currentMonth != MONTHS[_startDateOfWeek.month - 1]) {
      setState(() {
        _currentMonth = MONTHS[_startDateOfWeek.month - 1];
      });
    }
  }

  bool _occurrenceDateIsInWeek(DateTime startTime) {
    return startTime.isBefore(DateTime(_startDateOfWeek.year, _startDateOfWeek.month, _startDateOfWeek.day, 18, 45).add(Duration(days: 5))) &&
    startTime.isAfter(DateTime(_startDateOfWeek.year, _startDateOfWeek.month, _startDateOfWeek.day, 8, 15));
  }

  Color _getTimeSlotColor(int index) {
    return index % 2 == 0 ? DARKER_COLOR : LIGHTER_COLOR;
  }

  void _openTimetableOccurrenceScreen(Subject subject, TimetableOccurrence timetableOccurrence) async {
    Map<String, dynamic> arguments = {
      "timetableOccurrence" : timetableOccurrence,
      "subject" : subject
    };
    Navigator.pushNamed(context, TimetableOccurrenceScreen.routeName, arguments: arguments);
  }

  bool _hasNextHour(int currentLectureIndex, TimetableOccurrence timetableOccurrence) {
    if(currentLectureIndex < START_TIMES.length - 1) {
      int nextStartingHour = int.parse((START_TIMES[currentLectureIndex + 1].split(":").first));
      int nextStartingMinute = int.parse((START_TIMES[currentLectureIndex + 1].split(":").last));
      return timetableOccurrence.endTime.hour > nextStartingHour
          || (timetableOccurrence.endTime.hour >= nextStartingHour
              && timetableOccurrence.endTime.minute > nextStartingMinute);
    }
    return false;
  }

  bool _hasPreviousHour(int currentLectureIndex, TimetableOccurrence timetableOccurrence) {
    if(currentLectureIndex != 0) {
      int previousEndHour = int.parse((END_TIMES[currentLectureIndex - 1].split(":").first));
      int previousEndingMinute = int.parse((END_TIMES[currentLectureIndex - 1].split(":").last));
      return timetableOccurrence.startTime.hour < previousEndHour
          || (timetableOccurrence.startTime.hour <= previousEndHour
              && timetableOccurrence.startTime.minute < previousEndingMinute);
    }
    return false;
  }

  BorderRadiusGeometry _getBorderRadius(int currentLectureIndex, TimetableOccurrence timetableOccurrence) {
    bool hasNextHour = _hasNextHour(currentLectureIndex, timetableOccurrence);
    bool hasPreviousHour = _hasPreviousHour(currentLectureIndex, timetableOccurrence);
    if(hasNextHour && hasPreviousHour) {
      return null;
    } else if(hasNextHour) {
      return const BorderRadius.vertical(top: Radius.circular(12.0));
    } else if(hasPreviousHour) {
      return const BorderRadius.vertical(bottom: Radius.circular(12.0));
    } else {
      return const BorderRadius.all(Radius.circular(12));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
        child: Stack(
          children: [
            _getMonth(),
            _getTimetable(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      title: const Center(child: Text('Stundenplan')),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.add),
          tooltip: 'Fach hinzufügen',
          onPressed: _openAddingSubjectScreen,
        ),
      ],
    );
  }

  Widget _getMonth() {
    return Container(
      decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: const BorderRadius.all(Radius.circular(8))
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _getNextButtonsAndMonth(),
        ),
      ),
    );
  }

  List<Widget> _getNextButtonsAndMonth() {
    List<Widget> widgets = [];
    widgets.add(InkWell(
        onTap: _openPreviousPage,
        child: Icon(Icons.navigate_before, color: Colors.white,)),
    );
    widgets.add(Text(_currentMonth, style: TextStyle(color: Colors.white, fontSize: TITLE_FONT_SIZE),));
    widgets.add(InkWell(
        onTap: _openNextPage,
        child: Icon(Icons.navigate_next, color: Colors.white,)),
    );
    return widgets;
  }

  Widget _getTimetable() {
    return Padding(
      padding: const EdgeInsets.only(top: 28.0),
      child: PageView.builder(
        onPageChanged: _onPageChanged,
        controller: _pageViewController,
        itemBuilder: _buildTimetablePage,
      ),
    );
  }

  Widget _buildTimetablePage(BuildContext context, int week) {
    return Column(
      children: [
        _getDays(),
        _getTimetableForDays(),
      ],
    );
  }

  Widget _getDays() {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: const BorderRadius.all(Radius.circular(8))
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(_timeSlotWidth, 8.0, 0.0, 8.0),
        child: Row(
          children: _getTextForDay(),
        ),
      ),
    );
  }

  List<Widget> _getTextForDay() {
    return List.generate(6, (index) {
      DateTime date = _startDateOfWeek.add(Duration(days: index));
      if(date.day == _today.day && date.month == _today.month && date.year == _today.year) {
        return Container(
          width: _timeSlotWidth,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(DAYS[index], style: TextStyle(color: Colors.white, fontSize: TITLE_FONT_SIZE)),
              Container(
                height: 24,
                width: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12)
                ),
                child: Center(child: Text(date.day.toString(), style: TextStyle(color: Theme.of(context).primaryColor, fontSize: TITLE_FONT_SIZE - 4)))
              )
            ],
          ),
        );
      } else {
        return Container(
          width: _timeSlotWidth,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(DAYS[index], style: TextStyle(
                  color: Colors.white, fontSize: TITLE_FONT_SIZE)),
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(date.day.toString(), style: TextStyle(
                    color: Colors.white, fontSize: TITLE_FONT_SIZE - 4)),
              )
            ],
          ),
        );
      }
    });
  }

  Widget _getTimetableForDays() {
    return BlocBuilder<TimetableBloc, TimetableState>(
        bloc: BlocProvider.of<TimetableBloc>(context),
        builder: (BuildContext context, TimetableState state) {
          if(state is TimetableLoading) {
            return _buildTimetableLoadingState();
          } else if(state is TimetableLoaded) {
            _subjects = state.subjects;
            return _buildTimetableLoadedState();
          }
          return _buildDefaultErrorState();
        }
    );
  }

  Widget _buildTimetableLoadingState() {
    return Expanded(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: START_TIMES.length,
        itemBuilder: _buildLectures,
      ),
    );
  }

  Widget _buildTimetableLoadedState() {
    return Expanded(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: START_TIMES.length,
        itemBuilder: _buildLectures,
      ),
    );
  }

  Widget _buildDefaultErrorState() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text("Ups! Es ist leider ein Fehler aufgetreten.\n Probier's später nochmal."),
    );
  }

  Widget _buildLectures(BuildContext context, int numberOfClass) {
    return Column(
      children: [
        Container(
          height: BREAK_SLOT_HEIGHT,
          color: Colors.white,
        ),
        SizedBox(
          height: TIME_SLOT_HEIGHT,
          child: Row(
            children: _getTimeSlots(numberOfClass),
          ),
        ),
      ],
    );
  }

  List<Widget> _getTimeSlots(int numberOfClass) {
    List<Widget> slots = [];
    slots.add(_getLectureTime(numberOfClass));
    if(_subjects != null && _subjects.length > 0) {
      slots.addAll(List.generate(6, (weekday) {
        for(Subject subject in _subjects) {
          for(Occurrence occurrence in subject.occurrences) {
            if(occurrence.timetableOccurrences != null) {
              for (TimetableOccurrence timetableOccurrence in occurrence.timetableOccurrences) {
                if (_occurrenceDateIsInWeek(timetableOccurrence.startTime) &&
                    timetableOccurrence.startTime.weekday == weekday + 1 &&
                    timetableOccurrence.startTime.hour <= int.parse(START_TIMES[numberOfClass].split(":").first) &&
                    timetableOccurrence.endTime.hour >= int.parse((END_TIMES[numberOfClass].split(":").first))) {

                  BorderRadiusGeometry borderRadius = _getBorderRadius(numberOfClass, timetableOccurrence);

                  return InkWell(
                    onTap: () => _openTimetableOccurrenceScreen(subject, timetableOccurrence),
                    child: Container(
                      width: _timeSlotWidth,
                      color: _getTimeSlotColor(weekday),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1.0, horizontal: 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                              color: occurrence.exercise ? Colors.white : subject.color,
                              border: occurrence.exercise ? Border.all(
                                  color: subject.color,
                                  width: 5.0,
                                  style: BorderStyle.solid
                              ) : null,
                              borderRadius: borderRadius
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(subject.shortName,
                                style: TextStyle(fontWeight: FontWeight.bold),),
                              Text(occurrence.room,
                                style: TextStyle(fontWeight: FontWeight.w500),),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
              }
            }
          }
        }
        return Container(
          width: _timeSlotWidth,
          color: _getTimeSlotColor(weekday),
        );
      }));
    } else {
      slots.addAll(List.generate(6, (index) {
        return Container(
          width: _timeSlotWidth,
          color: _getTimeSlotColor(index),
        );
      }));
    }
    return slots;
  }

  Widget _getLectureTime(int index) {
    return Container(
      width: _timeSlotWidth,
      color: LIGHTER_COLOR,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(START_TIMES[index]),
            Text(END_TIMES[index]),
          ],
        ),
      ),
    );
  }
}