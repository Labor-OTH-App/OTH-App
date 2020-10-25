import 'package:auto_size_text/auto_size_text.dart';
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
  static const LECTURE_DURATION = Duration(hours: 1, minutes: 30);
  static const TIME_SLOT_HEIGHT = 80.0;
  static const BREAK_SLOT_HEIGHT = 4.0;
  static const LECTURE_PADDING = 1.0;
  static const TITLE_FONT_SIZE = 18.0;
  static const LIGHTER_COLOR = Color.fromRGBO(242, 242, 242, 1);
  static const DARKER_COLOR = Color.fromRGBO(224, 224, 224, 1);
  double _timeSlotWidth;
  PageController _pageViewController;
  DateTime _today;
  DateTime _startDateOfWeek;
  String _currentMonth;
  List<Subject> _subjects;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _pageViewController = PageController(initialPage: 999);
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
    return startTime.isBefore(DateTime(_startDateOfWeek.year, _startDateOfWeek.month, _startDateOfWeek.day, 18, 46).add(Duration(days: 5))) &&
    startTime.isAfter(DateTime(_startDateOfWeek.year, _startDateOfWeek.month, _startDateOfWeek.day, 8, 14));
  }

  bool _occurrenceIsInTimeSlot(int weekday, int timeSlotNr, TimetableOccurrence occ) {
    if(_occurrenceDateIsInWeek(occ.startTime) && occ.startTime.weekday == weekday + 1 ) {

      int startingHourOfTimeslot = int.parse(START_TIMES[timeSlotNr].split(":").first);
      int startingMinuteOfTimeslot = int.parse(START_TIMES[timeSlotNr].split(":").last);
      DateTime lectureStartTime = DateTime(occ.startTime.year, occ.startTime.month, occ.startTime.day, startingHourOfTimeslot, startingMinuteOfTimeslot);
      DateTime lectureEndTime = lectureStartTime.add(LECTURE_DURATION);

      bool _startIsInTimeslot = occ.startTime.compareTo(lectureStartTime) >= 0 && occ.startTime.compareTo(lectureEndTime) < 0;
      bool _endIsInTimeslot = occ.endTime.compareTo(lectureStartTime) > 0 && occ.endTime.compareTo(lectureEndTime) <= 0;
      bool _timeslotIsInBetween = occ.startTime.compareTo(lectureStartTime) < 0 && occ.endTime.compareTo(lectureEndTime) > 0;

      return _startIsInTimeslot || _endIsInTimeslot || _timeslotIsInBetween;
    }
    return false;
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

  BorderRadiusGeometry _getBorderRadius(bool hasNextHour, bool hasPreviousHour) {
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

  EdgeInsetsGeometry _calculatePadding(bool hasNextHour, bool hasPreviousHour) {
    if(hasNextHour && hasPreviousHour) {
      return const EdgeInsets.symmetric(horizontal: LECTURE_PADDING);
    } else if(hasNextHour) {
      return const EdgeInsets.fromLTRB(LECTURE_PADDING, LECTURE_PADDING, LECTURE_PADDING, 0.0);
    } else if(hasPreviousHour) {
      return const EdgeInsets.fromLTRB(LECTURE_PADDING, 0.0, LECTURE_PADDING, LECTURE_PADDING);
    } else {
      return const EdgeInsets.all(LECTURE_PADDING);
    }
  }

  List<double> _calculateHeights(int currentLectureIndex, TimetableOccurrence timetableOccurrence, bool hasNextHour, bool hasPreviousHour ) {
    DateTime occurrenceStart = timetableOccurrence.startTime;
    DateTime occurrenceEnd = timetableOccurrence.endTime;

    int startHour = int.parse((START_TIMES[currentLectureIndex].split(":").first));
    int startMinute = int.parse((START_TIMES[currentLectureIndex].split(":").last));
    DateTime lectureStartTime = DateTime(occurrenceStart.year, occurrenceStart.month, occurrenceStart.day, startHour, startMinute);
    DateTime lectureEndTime = lectureStartTime.add(LECTURE_DURATION);

    List<double> heights;
    if(occurrenceStart.isAfter(lectureStartTime) && occurrenceEnd.isBefore(lectureEndTime)) {
      double containerHeightBefore = (occurrenceStart.difference(lectureStartTime).inMinutes / 90) * TIME_SLOT_HEIGHT;
      double containerHeightAfter = (lectureEndTime.difference(occurrenceEnd).inMinutes / 90) * TIME_SLOT_HEIGHT;
      heights = [containerHeightBefore, TIME_SLOT_HEIGHT - containerHeightBefore - containerHeightAfter, containerHeightAfter];
    } else if(occurrenceStart.isAfter(lectureStartTime)) {
      double lectureHeight = (lectureEndTime.difference(occurrenceStart).inMinutes / 90) * TIME_SLOT_HEIGHT;
      heights = [TIME_SLOT_HEIGHT - lectureHeight, lectureHeight, 0.0];
    } else if(occurrenceEnd.isBefore(lectureEndTime)) {
      double lectureHeight = (occurrenceEnd.difference(lectureStartTime).inMinutes / 90) * TIME_SLOT_HEIGHT;
      heights = [0.0, lectureHeight, TIME_SLOT_HEIGHT - lectureHeight];
    } else {
      heights = [0.0, TIME_SLOT_HEIGHT, 0.0];
    }

    if(hasNextHour && hasPreviousHour) {
      return heights;
    } else if(hasNextHour || hasPreviousHour) {
      heights[1] -= LECTURE_PADDING;
      return heights;
    } else {
      heights[1] -= LECTURE_PADDING * 2;
      return heights;
    }
  }

  BoxBorder _calculateBorder(Color color, bool hasNextHour, bool hasPreviousHour) {
    if(hasNextHour && hasPreviousHour) {
      return Border.symmetric(
        vertical: BorderSide(
          color: color,
          width: 5.0,
          style: BorderStyle.solid
        ),
      );
    } else if(hasNextHour) {
      return Border.all(
          color: color,
          width: 5.0,
          style: BorderStyle.solid
      );
    } else if(hasPreviousHour) {
      return Border.all(
          color: color,
          width: 5.0,
          style: BorderStyle.solid
      );
    } else {
      return Border.all(
          color: color,
          width: 5.0,
          style: BorderStyle.solid
      );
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
      title: Text('STUNDENPLAN'),
      centerTitle: true,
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
        _getTimetableForDays(week),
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
        return _getDayWidget(index, date);
      } else {
        return _getTodayWidget(index, date);
      }
    });
  }

  Widget _getDayWidget(int index, DateTime date) {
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
  }

  Widget _getTodayWidget(int index, DateTime date) {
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

  Widget _getTimetableForDays(int week) {
    return BlocBuilder<TimetableBloc, TimetableState>(
        bloc: BlocProvider.of<TimetableBloc>(context),
        builder: (BuildContext context, TimetableState state) {
          if(state is TimetableLoading) {
            return _buildTimetableLoadingState(week);
          } else if(state is TimetableLoaded) {
            _subjects = state.subjects;
            return _buildTimetableLoadedState(week);
          }
          return _buildDefaultErrorState();
        }
    );
  }

  Widget _buildTimetableLoadingState(int week) {
    return Expanded(
      child: CustomPaint(
        foregroundPainter: CurrentTimeIndicatorPainter(
          controller: _scrollController,
          timeslotWidth: _timeSlotWidth,
          timeSlotHeight: TIME_SLOT_HEIGHT,
          breakHeight: BREAK_SLOT_HEIGHT,
          week: week,
        ),
        child: ListView.builder(
          shrinkWrap: true,
          controller: _scrollController,
          itemCount: START_TIMES.length,
          itemBuilder: (context, index) {
            return _buildLectures(context, index, week);
          },
        ),
      ),
    );
  }

  Widget _buildTimetableLoadedState(int week) {
    return Expanded(
      child: CustomPaint(
        foregroundPainter: CurrentTimeIndicatorPainter(
          controller: _scrollController,
          timeslotWidth: _timeSlotWidth,
          timeSlotHeight: TIME_SLOT_HEIGHT,
          breakHeight: BREAK_SLOT_HEIGHT,
          week: week,
        ),
        child: ListView.builder(
          shrinkWrap: true,
          controller: _scrollController,
          itemCount: START_TIMES.length,
          itemBuilder: (context, index) {
            return _buildLectures(context, index, week);
          },
        ),
      ),
    );
  }

  Widget _buildDefaultErrorState() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text("Ups! Es ist leider ein Fehler aufgetreten.\n Probier's später nochmal."),
    );
  }

  Widget _buildLectures(BuildContext context, int numberOfClass, int week) {
    return Column(
      children: _getbreaksAndLectures(numberOfClass),
    );
  }

  List<Widget> _getbreaksAndLectures(int numberOfClass) {
    List<Widget> breaks = [];
    List<Widget> lectures = [];
    lectures.add(_getLectureTime(numberOfClass));
    breaks.add(_getRegularBreakWidget());
    if(_subjects != null && _subjects.length > 0) {
      lectures.addAll(List.generate(6, (weekday) {
        for(Subject subject in _subjects) {
          for(Occurrence occurrence in subject.occurrences) {
            if(occurrence.timetableOccurrences != null) {
              for (TimetableOccurrence timetableOccurrence in occurrence.timetableOccurrences) {
                if (_occurrenceIsInTimeSlot(weekday, numberOfClass, timetableOccurrence)) {

                  bool hasPreviousHour = _hasPreviousHour(numberOfClass, timetableOccurrence);

                  if(hasPreviousHour) {
                    breaks.add(_getBreakInBetweenOccurrences(occurrence, weekday, subject.color));
                  } else {
                    breaks.add(_getRegularBreakWidget());
                  }

                  return _getTimetableOccurrenceWidget(
                    hasPreviousHour: hasPreviousHour,
                    numberOfClass: numberOfClass,
                    occurrence: occurrence,
                    timetableOccurrence: timetableOccurrence,
                    subject: subject,
                    weekday: weekday,
                  );
                }
              }
            }
          }
        }

        breaks.add(_getRegularBreakWidget());

        return _getEmptyTimeslot(weekday);
      }));
    } else {
      breaks.addAll(List.generate(6, (index) => _getRegularBreakWidget()));

      lectures.addAll(List.generate(6, (index) => _getEmptyTimeslot(index)));
    }
    return [
      SizedBox(
        height: BREAK_SLOT_HEIGHT,
        child: Row(
          children: breaks,
        ),
      ),
      SizedBox(
        height: TIME_SLOT_HEIGHT,
        child: Row(
          children: lectures,
        ),
      ),
    ];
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

  Widget _getRegularBreakWidget() {
    return Container(
      width: _timeSlotWidth,
      color: Colors.white,
    );
  }

  Widget _getBreakInBetweenOccurrences(Occurrence occurrence, int weekday, Color breakColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: LECTURE_PADDING),
      child: Stack(
        children: [
          Container(
            width: _timeSlotWidth - LECTURE_PADDING * 2,
            decoration: BoxDecoration(
              color: occurrence.exercise ? _getTimeSlotColor(weekday) : breakColor,
              border: occurrence.exercise ? Border.symmetric(
                horizontal: BorderSide(
                    color: breakColor,
                    width: 3.0,
                    style: BorderStyle.solid
                ),
              ) : null,
            ),
          ),
          occurrence.exercise ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0),
            child: Container(
              width: _timeSlotWidth - 12,
              color: _getTimeSlotColor(weekday),
            ),
          ) : Container(),
        ],
      ),
    );
  }

  Widget _getTimetableOccurrenceWidget({int weekday, Subject subject, TimetableOccurrence timetableOccurrence,
      Occurrence occurrence, bool hasPreviousHour, int numberOfClass}) {

    bool hasNextHour = _hasNextHour(numberOfClass, timetableOccurrence);

    BorderRadiusGeometry borderRadius = _getBorderRadius(hasNextHour, hasPreviousHour);
    EdgeInsetsGeometry padding = _calculatePadding(hasNextHour, hasPreviousHour);
    // 0: heightBefore, 1: heightOfOccurrence, 2: heightAfter
    List<double> heights = _calculateHeights(numberOfClass, timetableOccurrence, hasNextHour, hasPreviousHour);

    BoxBorder border;
    if(timetableOccurrence.exercise)
      border = _calculateBorder(subject.color, hasNextHour, hasPreviousHour);

    return Column(
      children: [
        InkWell(
          onTap: _openAddingSubjectScreen,
          child: Container(
            width: _timeSlotWidth,
            height: 80 - heights[0] > 13 ? heights[0] : 67,
            color: _getTimeSlotColor(weekday),
          ),
        ),
        InkWell(
          onTap: () => _openTimetableOccurrenceScreen(subject, timetableOccurrence),
          child: Container(
            width: _timeSlotWidth,
            color: _getTimeSlotColor(weekday),
            child: Padding(
              padding: padding,
              child: Stack(
                children: [
                  Container(
                    height: heights[1] > 12 ? heights[1] : 12,
                    decoration: BoxDecoration(
                        color: occurrence.exercise ? Colors.transparent : subject.color,
                        border: border,
                        borderRadius: borderRadius
                    ),
                    child: heights[1] >= 36 ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: AutoSizeText(subject.shortName,
                                style: TextStyle(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                minFontSize: 10,
                              ),
                            ),
                          ),
                          Expanded(
                            child: AutoSizeText(timetableOccurrence.room,
                              style: TextStyle(fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              minFontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ) : Container(),
                  ),
                  occurrence.exercise && hasNextHour ? Padding(
                    padding: EdgeInsets.fromLTRB(5.0, heights[1] - 8.0 < 0 ? 6 : heights[1] - 8, 5.0, 0.0),
                    child: Container(
                      height: heights[1] < 8.0 ? 6 : 8,
                      color: _getTimeSlotColor(weekday),
                    ),
                  ) : Container(),
                  occurrence.exercise && hasPreviousHour ? Padding(
                    padding: EdgeInsets.fromLTRB(5.0, 0.0, 5.0, 0.0),
                    child: Container(
                      height: heights[1] < 0 ? 6 : 8,
                      color: _getTimeSlotColor(weekday),
                    ),
                  ) : Container(),
                ],
              ),
            ),
          ),
        ),
        InkWell(
          onTap: _openAddingSubjectScreen,
          child: Container(
            width: _timeSlotWidth,
            height: 80 - heights[2] > 13 ? heights[2] : 67,
            color: _getTimeSlotColor(weekday),
          ),
        ),
      ],
    );
  }

  Widget _getEmptyTimeslot(int weekday) {
    return InkWell(
      onTap: _openAddingSubjectScreen,
      child: Container(
        width: _timeSlotWidth,
        color: _getTimeSlotColor(weekday),
      ),
    );
  }
}

class CurrentTimeIndicatorPainter extends CustomPainter {
  CurrentTimeIndicatorPainter({
    @required this.controller,
    this.timeslotWidth,
    this.timeSlotHeight,
    this.breakHeight,
    this.week,
    Listenable repaint,
  })  : assert(controller != null),
        _paint = Paint()..color = Colors.black;

  final ScrollController controller;
  final Paint _paint;
  final double timeslotWidth;
  final double timeSlotHeight;
  final double breakHeight;
  final int week;

  @override
  void paint(Canvas canvas, Size size) {
  DateTime now = DateTime.now();
  double height = -1;

  int breakSlot = _isInBreakSlot(now);
  if(breakSlot != -1)
    height = breakSlot * timeSlotHeight + breakSlot * breakHeight + breakHeight / 2 - controller.offset;

  double timeSlotOffset = _getTimeSlotOffset(now);
  if(timeSlotOffset != -1)
    height = timeSlotOffset - controller.offset;

  if(week != 999 || now.weekday == DateTime.sunday || now.isBefore(DateTime(now.year, now.month, now.day, 8, 14))
  || now.isAfter(DateTime(now.year, now.month, now.day, 20, 15)) || height < 0) {
    return;
  }


    canvas
      ..drawCircle(Offset(timeslotWidth * now.weekday, height), 4, _paint)
      ..drawLine(
          Offset(timeslotWidth * now.weekday + 4, height),
          Offset(timeslotWidth * now.weekday + timeslotWidth, height),
          _paint,
      );
  }

  @override
  bool shouldRepaint(CurrentTimeIndicatorPainter oldDelegate) =>
      _paint.color != oldDelegate._paint.color;

  int _isInBreakSlot(DateTime time) {
    if(time.isAfter(DateTime(time.year, time.month, time.day, 9, 45)) && time.isBefore(DateTime(time.year, time.month, time.day, 10, 00)))
      return 1;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 11, 30)) && time.isBefore(DateTime(time.year, time.month, time.day, 11, 45)))
      return 2;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 13, 15)) && time.isBefore(DateTime(time.year, time.month, time.day, 13, 30)))
      return 3;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 15, 00)) && time.isBefore(DateTime(time.year, time.month, time.day, 15, 15)))
      return 4;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 16, 45)) && time.isBefore(DateTime(time.year, time.month, time.day, 17, 00)))
      return 5;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 18, 30)) && time.isBefore(DateTime(time.year, time.month, time.day, 18, 45)))
      return 6;
    else
      return -1;
  }

  double _getTimeSlotOffset(DateTime time) {
    if(time.isAfter(DateTime(time.year, time.month, time.day, 8, 14)) && time.isBefore(DateTime(time.year, time.month, time.day, 9, 46)))
      return time.difference(DateTime(time.year, time.month, time.day, 8, 15)).inMinutes* (timeSlotHeight / 90) + breakHeight;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 9, 59)) && time.isBefore(DateTime(time.year, time.month, time.day, 11, 31)))
      return time.difference(DateTime(time.year, time.month, time.day, 10, 00)).inMinutes * (timeSlotHeight / 90) + timeSlotHeight + breakHeight * 2;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 11, 44)) && time.isBefore(DateTime(time.year, time.month, time.day, 13, 16)))
      return time.difference(DateTime(time.year, time.month, time.day, 11, 45)).inMinutes * (timeSlotHeight / 90) + timeSlotHeight * 2 + breakHeight * 3;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 13, 29)) && time.isBefore(DateTime(time.year, time.month, time.day, 15, 01)))
      return time.difference(DateTime(time.year, time.month, time.day, 13, 30)).inMinutes * (timeSlotHeight / 90) + timeSlotHeight * 3 + breakHeight * 4;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 15, 14)) && time.isBefore(DateTime(time.year, time.month, time.day, 16, 46)))
      return time.difference(DateTime(time.year, time.month, time.day, 15, 15)).inMinutes * (timeSlotHeight / 90) + timeSlotHeight * 4 + breakHeight * 5;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 16, 59)) && time.isBefore(DateTime(time.year, time.month, time.day, 18, 31)))
      return time.difference(DateTime(time.year, time.month, time.day, 17, 00)).inMinutes * (timeSlotHeight / 90) + timeSlotHeight * 5 + breakHeight * 6;
    else if(time.isAfter(DateTime(time.year, time.month, time.day, 18, 44)) && time.isBefore(DateTime(time.year, time.month, time.day, 20, 16)))
      return time.difference(DateTime(time.year, time.month, time.day, 18, 45)).inMinutes * (timeSlotHeight / 90) + timeSlotHeight * 6 + breakHeight * 7;
    else
      return -1;
  }
}
