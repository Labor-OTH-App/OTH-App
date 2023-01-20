import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/helpers/timetable/timetable_timechange_helper.dart';
import 'package:oth_app/models/meta/holiday.dart';
import 'package:oth_app/models/timetable/add_subject_screen_arguments.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/models/timetable/timetable_occurrence_screen_arguments.dart';
import 'package:oth_app/screens/timetable/add_subject_screen.dart';
import 'package:oth_app/screens/timetable/subjects_overview_screen.dart';
import 'package:oth_app/screens/timetable/timetable_occurrence_screen.dart';
import 'package:oth_app/widgets/timetable/dialogs/export_calendar_dialog.dart';

class TimetableScreen extends StatefulWidget {
  static const routeName = '/timetable-screen';

  const TimetableScreen({Key key}) : super(key: key);

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  static const startTimes = [
    '8:15',
    '10:00',
    '11:45',
    '13:45',
    '15:30',
    '17:15',
    '19:00'
  ];
  static const endTimes = [
    '9:45',
    '11:30',
    '13:30',
    '15:15',
    '17:00',
    '18:45',
    '20:30'
  ];
  static const defaultLectureDuration = Duration(hours: 1, minutes: 30);
  static const longLectureDuration = Duration(hours: 1, minutes: 45);
  static const defaultTimeSlotHeight = 80.0;
  static const longTimeSlotHeight = 103.0;
  static const breakSlotHeight = 4.0;
  static const lecturePadding = 1.5;
  static const titleFontSize = 18.0;
  static const lighterColor = Color.fromRGBO(242, 242, 242, 1);
  static const darkerColor = Color.fromRGBO(224, 224, 224, 1);

  AppLocalizations _loc;

  double _timeSlotWidth;
  PageController _pageViewController;
  DateTime _today;
  DateTime _startDateOfWeek;
  String _currentMonth;
  bool _usedPrevNextButton;
  List<DateTime> _lectureStartDates;
  List<DateTime> _lectureEndDates;
  List<Subject> _subjects;
  ScrollController _scrollController;
  final List<Holiday> _holidays = [];
  bool calendarSelected = false;
  String selectedCalendar = '';
  int _currentWeekOfYear;

  @override
  void initState() {
    _setHolidays();
    super.initState();

    _usedPrevNextButton = false;
    _pageViewController = PageController(initialPage: 999);
    _setStartDateOfWeekAndLectures();

    SchedulerBinding.instance.addPostFrameCallback((_) {
      _currentMonth = getLocalizedMonthName(context, _startDateOfWeek.month);
      _currentWeekOfYear = calculateWeekNumber(_startDateOfWeek);
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timeSlotWidth = (MediaQuery.of(context).size.width - 16) / 7;
  }

  /// Calculates number of weeks for a given year as per https://en.wikipedia.org/wiki/ISO_week_date#Weeks_per_year
  int numOfWeeks(int year) {
    final DateTime dec28 = DateTime(year, 12, 28);
    final int dayOfDec28 = int.parse(DateFormat('D').format(dec28));
    return ((dayOfDec28 - dec28.weekday + 10) / 7).floor();
  }

  /// Calculates week number from a date as per https://en.wikipedia.org/wiki/ISO_week_date#Calculation
  int calculateWeekNumber(DateTime date) {
    final int dayOfYear = int.parse(DateFormat('D').format(date));
    int woy = ((dayOfYear - date.weekday + 10) / 7).floor();
    if (woy < 1) {
      woy = numOfWeeks(date.year - 1);
    } else if (woy > numOfWeeks(date.year)) {
      woy = 1;
    }
    return woy;
  }

  void _setStartDateOfWeekAndLectures() {
    final DateTime now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    final int weekday = _today.weekday;
    if (weekday == 1) {
      _startDateOfWeek = _today;
    } else if (weekday == 7) {
      _startDateOfWeek = _today.add(const Duration(days: 1));
    } else {
      _startDateOfWeek = _today.subtract(Duration(days: weekday - 1));
    }
    _lectureStartDates = List.generate(
      7,
      (index) => DateTime(
        _startDateOfWeek.year,
        _startDateOfWeek.month,
        _startDateOfWeek.day,
        8,
        15,
      ).add(Duration(hours: index * 1, minutes: index * 45)),
    );
    _lectureEndDates = List.generate(
      7,
      (index) => DateTime(
        _startDateOfWeek.year,
        _startDateOfWeek.month,
        _startDateOfWeek.day,
        9,
        45,
      ).add(Duration(hours: index * 1, minutes: index * 45)),
    );
    // In order to account for the long time slot at starting time 11:45, 15 minutes need to be added to all subsequent date times
    _lectureStartDates = _lectureStartDates
        .asMap()
        .map(
          (index, value) => index >= 3
              ? MapEntry(index, value.add(const Duration(minutes: 15)))
              : MapEntry(index, value),
        )
        .values
        .toList();
    _lectureEndDates = _lectureEndDates
        .asMap()
        .map(
          (index, value) => index >= 2
              ? MapEntry(index, value.add(const Duration(minutes: 15)))
              : MapEntry(index, value),
        )
        .values
        .toList();
  }

  void _setHolidays() {
    final MetaDataState state = BlocProvider.of<MetaDataBloc>(context).state;
    if (state is MetaDataLoaded) {
      for (final Holiday holiday in state.metaData.holidays) {
        if (state.metaData.holidays.any(
          (h) =>
              holiday.start.compareTo(h.start) >= 0 &&
              holiday.end.compareTo(h.end) <= 0 &&
              !(holiday.start.isAtSameMomentAs(h.start) &&
                  holiday.end.isAtSameMomentAs(h.end)),
        )) {
          continue;
        } else {
          _holidays.add(holiday);
        }
      }
    }
  }

  DateTime _calculateTimeSlotStart(int weekday, int timeSlot) {
    final int timeSlotStartHour =
        int.parse(startTimes[timeSlot].split(':').first);
    final int timeSlotStartMinute =
        int.parse(startTimes[timeSlot].split(':').last);
    return changeDaysSecure(_startDateOfWeek, weekday)
        .add(Duration(hours: timeSlotStartHour))
        .add(Duration(minutes: timeSlotStartMinute));
  }

  Future<void> _openAddingSubjectScreen({DateTime timeSlotStartDate}) async =>
      Navigator.of(context).pushNamed(
        AddSubjectScreen.routeName,
        arguments:
            AddSubjectScreenArguments(timeSlotStartDate: timeSlotStartDate),
      );

  Future<void> _openSubjectOverviewScreen() async =>
      Navigator.of(context).pushNamed(SubjectsOverviewScreen.routeName);

  Future<void> _addSubject() async =>
      Navigator.of(context).pushNamed(AddSubjectScreen.routeName);

  // When using arrow buttons to change page, set variable state because
  // _pageViewController.previousPage triggers the _onPageChanged function
  // so the page jumps 2 weeks
  void setUsedPrevNextCalenderButton({bool used}) {
    setState(() {
      _usedPrevNextButton = used;
    });
  }

  void _setCurrentMonthText() {
    if (_currentMonth !=
        getLocalizedMonthName(context, _startDateOfWeek.month)) {
      _currentMonth = getLocalizedMonthName(context, _startDateOfWeek.month);
      setState(() {});
    }
  }

  void _setNextStartWeek() {
    setState(() {
      _startDateOfWeek = changeDaysSecure(_startDateOfWeek, 7);
    });
  }

  void _setPreviousStartWeek() {
    setState(() {
      _startDateOfWeek = changeDaysSecure(_startDateOfWeek, -7);
    });
  }

  void _setWeekOfYear() {
    setState(() {
      _currentWeekOfYear = calculateWeekNumber(_startDateOfWeek);
    });
  }

  Future<void> _openPreviousPage() async {
    setUsedPrevNextCalenderButton(used: true);
    await _pageViewController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
    _setPreviousStartWeek();
    _setCurrentMonthText();
    _setWeekOfYear();
  }

  Future<void> _openNextPage() async {
    setUsedPrevNextCalenderButton(used: true);
    await _pageViewController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
    _setNextStartWeek();
    _setCurrentMonthText();
    _setWeekOfYear();
  }

  void _onPageChanged(int page) {
    if (_usedPrevNextButton) {
      setUsedPrevNextCalenderButton(used: false);
    } else {
      if (page > _pageViewController.page) {
        _setNextStartWeek();
        _setWeekOfYear();
      } else if (page < _pageViewController.page) {
        _setPreviousStartWeek();
        _setWeekOfYear();
      }
      _setCurrentMonthText();
    }
  }

  Color _getTimeSlotColor(int index) =>
      index.isEven ? darkerColor : lighterColor;

  Future<void> _openTimetableOccurrenceScreen(
    Subject subject,
    TimetableOccurrence timetableOccurrence,
  ) async =>
      Navigator.pushNamed(
        context,
        TimetableOccurrenceScreen.routeName,
        arguments:
            TimetableOccurrenceScreenArguments(subject, timetableOccurrence),
      );

  bool _isLongSlot(int currentLectureIndex) {
    final int startHour =
        int.parse(startTimes[currentLectureIndex].split(':').first);
    final int startMinute =
        int.parse(startTimes[currentLectureIndex].split(':').last);

    if (startHour == 11 && startMinute == 45) {
      return true;
    }
    return false;
  }

  List<double> _calculateHeights(
    int currentLectureIndex,
    TimetableOccurrence timetableOccurrence,
  ) {
    final int startHour =
        int.parse(startTimes[currentLectureIndex].split(':').first);
    final int startMinute =
        int.parse(startTimes[currentLectureIndex].split(':').last);

    if (_isLongSlot(currentLectureIndex)) {
      return _calculateHeightsForLongSlot(
        currentLectureIndex,
        timetableOccurrence,
        startHour,
        startMinute,
      );
    }
    return _calculateHeightsForNormalSlot(
      currentLectureIndex,
      timetableOccurrence,
      startHour,
      startMinute,
    );
  }

  List<double> _calculateHeightsForNormalSlot(
    int currentLectureIndex,
    TimetableOccurrence timetableOccurrence,
    int startHour,
    int startMinute,
  ) {
    final DateTime occurrenceStart = timetableOccurrence.startTime;
    final DateTime occurrenceEnd = timetableOccurrence.endTime;
    final DateTime lectureStartTime = DateTime(
      occurrenceStart.year,
      occurrenceStart.month,
      occurrenceStart.day,
      startHour,
      startMinute,
    );
    final DateTime lectureEndTime =
        lectureStartTime.add(defaultLectureDuration);

    List<double> heights;
    if (occurrenceStart.isAfter(lectureStartTime) &&
        occurrenceEnd.isBefore(lectureEndTime)) {
      final double containerHeightBefore =
          (occurrenceStart.difference(lectureStartTime).inMinutes / 90) *
              defaultTimeSlotHeight;
      final double containerHeightAfter =
          (lectureEndTime.difference(occurrenceEnd).inMinutes / 90) *
              defaultTimeSlotHeight;
      heights = [
        containerHeightBefore,
        defaultTimeSlotHeight - containerHeightBefore - containerHeightAfter,
        containerHeightAfter
      ];
    } else if (occurrenceStart.isAfter(lectureStartTime)) {
      final double lectureHeight =
          (lectureEndTime.difference(occurrenceStart).inMinutes / 90) *
              defaultTimeSlotHeight;
      heights = [defaultTimeSlotHeight - lectureHeight, lectureHeight, 0.0];
    } else if (occurrenceEnd.isBefore(lectureEndTime)) {
      final double lectureHeight =
          (occurrenceEnd.difference(lectureStartTime).inMinutes / 90) *
              defaultTimeSlotHeight;
      heights = [0.0, lectureHeight, defaultTimeSlotHeight - lectureHeight];
    } else {
      heights = [0.0, defaultTimeSlotHeight, 0.0];
    }

    // 0: heightBefore, 1: heightOfOccurrence, 2: heightAfter
    return heights;
  }

  List<double> _calculateHeightsForLongSlot(
    int currentLectureIndex,
    TimetableOccurrence timetableOccurrence,
    int startHour,
    int startMinute,
  ) {
    final DateTime occurrenceStart = timetableOccurrence.startTime;
    final DateTime occurrenceEnd = timetableOccurrence.endTime;
    final DateTime lectureStartTime = DateTime(
      occurrenceStart.year,
      occurrenceStart.month,
      occurrenceStart.day,
      startHour,
      startMinute,
    );
    final DateTime lectureEndTime = lectureStartTime.add(longLectureDuration);

    List<double> heights;
    if (occurrenceStart.isAfter(lectureStartTime) &&
        occurrenceEnd.isBefore(lectureEndTime)) {
      final double containerHeightBefore =
          (occurrenceStart.difference(lectureStartTime).inMinutes / 105) *
              longTimeSlotHeight;
      final double containerHeightAfter =
          (lectureEndTime.difference(occurrenceEnd).inMinutes / 105) *
              longTimeSlotHeight;
      heights = [
        containerHeightBefore,
        longTimeSlotHeight - containerHeightBefore - containerHeightAfter,
        containerHeightAfter
      ];
    } else if (occurrenceStart.isAfter(lectureStartTime)) {
      final double lectureHeight =
          (lectureEndTime.difference(occurrenceStart).inMinutes / 105) *
              longTimeSlotHeight;
      heights = [longTimeSlotHeight - lectureHeight, lectureHeight, 0.0];
    } else if (occurrenceEnd.isBefore(lectureEndTime)) {
      final double lectureHeight =
          (occurrenceEnd.difference(lectureStartTime).inMinutes / 105) *
              longTimeSlotHeight;
      heights = [0.0, lectureHeight, longTimeSlotHeight - lectureHeight];
    } else {
      heights = [0.0, longTimeSlotHeight, 0.0];
    }

    // 0: heightBefore, 1: heightOfOccurrence, 2: heightAfter
    return heights;
  }

  Future<void> _showHolidayDialog(BuildContext context) async => showDialog(
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Text(_loc.timetable_alert_dialog_title),
          content: Text(_loc.timetable_alert_dialog_content),
          actions: [
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text(
                _loc.timetable_alert_dialog_okay,
                style: const TextStyle(color: Colors.black),
              ),
            ),
          ],
        ),
        context: context,
      );

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
        child: Stack(
          children: [
            _getMonth(),
            _getTimetable(),
          ],
        ),
      ),
      floatingActionButton: _addSubjectFab(),
    );
  }

  Widget _buildAppBar() => AppBar(
        title: Text(_loc.timetable_title.toUpperCase()),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.download_rounded, size: 28),
            tooltip: _loc.timetable_app_bar_export,
            onPressed: showExportDialog,
          ),
          IconButton(
            icon: const Icon(Icons.school, size: 28),
            tooltip: _loc.timetable_app_bar_subject_overview,
            onPressed: _openSubjectOverviewScreen,
          ),
        ],
      );

  Widget _getMonth() => Container(
        height: 48,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _getNextButtonsAndMonth(),
          ),
        ),
      );

  List<Widget> _getNextButtonsAndMonth() {
    final List<Widget> widgets = [];
    widgets.add(
      InkWell(
        onTap: _openPreviousPage,
        child: Icon(
          Icons.navigate_before,
          size: 32,
          color: Colors.white,
          semanticLabel: _loc.timetable_previous_week,
        ),
      ),
    );
    widgets.add(
      Text(
        _currentMonth ?? '',
        style: const TextStyle(color: Colors.white, fontSize: titleFontSize),
      ),
    );
    widgets.add(
      InkWell(
        onTap: _openNextPage,
        child: Icon(
          Icons.navigate_next,
          size: 32,
          color: Colors.white,
          semanticLabel: _loc.timetable_next_week,
        ),
      ),
    );
    return widgets;
  }

  Widget _getTimetable() => Padding(
        padding: const EdgeInsets.only(top: 34),
        child: PageView.builder(
          onPageChanged: _onPageChanged,
          controller: _pageViewController,
          itemBuilder: _buildTimetablePage,
        ),
      );

  Widget _buildTimetablePage(BuildContext context, int week) => Column(
        children: [
          _getDays(),
          _getTimetableForDays(week - 999),
        ],
      );

  Widget _getDays() => Container(
        height: 64,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: Row(
          children: [
            _getCalendarWeek(),
            const VerticalDivider(
              color: Colors.grey,
              thickness: 1,
              indent: 0,
              endIndent: 0,
              width: 0,
            ),
            _getDaysOfWeek()
          ],
        ),
      );

  Widget _getDaysOfWeek() => Padding(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
        child: Row(
          children: _getTextForDay(),
        ),
      );

  Widget _getCalendarWeek() => Container(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
        width: _timeSlotWidth,
        child: Column(
          children: [
            Text(
              _loc.timetable_cw_abbr,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: titleFontSize,
              ),
            ),
            Container(
              height: 24,
              width: 24,
              padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  _currentWeekOfYear.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: titleFontSize - 4,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  List<Widget> _getTextForDay() => List.generate(6, (index) {
        final DateTime date = changeDaysSecure(_startDateOfWeek, index);
        if (date.day == _today.day &&
            date.month == _today.month &&
            date.year == _today.year) {
          return _getDayWidget(index, date);
        } else {
          return _getTodayWidget(index, date);
        }
      });

  Widget _getDayWidget(int index, DateTime date) => SizedBox(
        width: _timeSlotWidth,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              getLocalizedWeekdayByIndex(context, index)[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: titleFontSize,
              ),
            ),
            Container(
              height: 24,
              width: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  date.day.toString(),
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontSize: titleFontSize - 4,
                  ),
                ),
              ),
            )
          ],
        ),
      );

  Widget _getTodayWidget(int index, DateTime date) => SizedBox(
        width: _timeSlotWidth,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              getLocalizedWeekdayByIndex(context, index)[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: titleFontSize,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                date.day.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: titleFontSize - 4,
                ),
              ),
            )
          ],
        ),
      );

  Widget _getTimetableForDays(int week) =>
      BlocBuilder<TimetableBloc, TimetableState>(
        bloc: BlocProvider.of<TimetableBloc>(context),
        builder: (context, state) {
          if (state is TimetableLoading) {
            return _buildTimetableLoadingState();
          } else if (state is TimetableLoaded) {
            _subjects = state.subjects;
            return _buildTimetableLoadedState(week);
          }
          return _buildDefaultErrorState();
        },
      );

  List<Widget> _getHolidayOverlays() {
    final List<Widget> holidayOverlays = [];

    for (final int weekday in [0, 1, 2, 3, 4, 5]) {
      for (final Holiday holiday in _holidays) {
        final DateTime holidayEnd = holiday.end
            .add(const Duration(days: 1))
            .subtract(const Duration(seconds: 1));
        final DateTime weekdayDate =
            changeDaysSecure(_startDateOfWeek, weekday);
        if (weekdayDate.compareTo(holiday.start) >= 0 &&
            weekdayDate.compareTo(holidayEnd) <= 0) {
          holidayOverlays.add(
            Padding(
              padding: EdgeInsets.only(left: _timeSlotWidth * (weekday + 1)),
              child: GestureDetector(
                onTap: () async => _showHolidayDialog(context),
                child: Container(
                  width: _timeSlotWidth,
                  height: defaultTimeSlotHeight * 7 + breakSlotHeight * 7,
                  color: const Color(0xffa840a8).withOpacity(0.9),
                ),
              ),
            ),
          );
        }
      }
    }
    return holidayOverlays;
  }

  Widget _buildTimetableLoadingState() => const Padding(
        padding: EdgeInsets.all(8),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );

  Widget _buildTimetableLoadedState(int week) {
    final List<Widget> widgets = [];
    int timeSlot = -1;
    _scrollController = ScrollController();

    widgets.add(
      ColoredBox(
        color: Colors.white,
        child: CustomPaint(
          foregroundPainter: CurrentTimeIndicatorPainter(
            controller: _scrollController,
            timeSlotWidth: _timeSlotWidth,
            timeSlotHeight: defaultTimeSlotHeight,
            breakHeight: breakSlotHeight,
            week: week + 999,
          ),
          child: AlignedGridView.count(
            controller: _scrollController,
            crossAxisCount: 7,
            shrinkWrap: true,
            itemCount: 49,
            mainAxisSpacing: breakSlotHeight,
            itemBuilder: (context, index) {
              // Make 11:45 - 13:30 time slot a big tile
              final double height = (index > 13 && index < 21)
                  ? longTimeSlotHeight
                  : defaultTimeSlotHeight;

              if (index % 7 == 0) {
                timeSlot++;
                return _getLectureTime(timeSlot, height);
              }
              return _lectureWidgets(timeSlot, index % 7 - 1, week);
            },
          ),
        ),
      ),
    );

    widgets.addAll(_getHolidayOverlays());

    return Expanded(
      child: SingleChildScrollView(
        child: Stack(
          children: widgets,
        ),
      ),
    );
  }

  Widget _lectureWidgets(int timeSlot, int weekday, int week) {
    final Map<Subject, TimetableOccurrence> timeSlotOccurrences = {};
    final List<Widget> lecturesOfTimeSlot = [];

    // check how many timetable occurrences are in one timeslot
    for (final Subject subject in _subjects) {
      for (final Occurrence occurrence in subject.occurrences) {
        for (final TimetableOccurrence timetableOccurrence
            in occurrence.timetableOccurrences) {
          DateTime timeSlotStart = _lectureStartDates[timeSlot]
              .add(Duration(days: weekday + week * 7));
          if (timeSlotStart.hour != _lectureStartDates[timeSlot].hour) {
            timeSlotStart = DateTime(
              timeSlotStart.year,
              timeSlotStart.month,
              timeSlotStart.day,
              _lectureStartDates[timeSlot].hour,
              timeSlotStart.minute,
            );
          }
          DateTime timeSlotEnd = _lectureEndDates[timeSlot]
              .add(Duration(days: weekday + week * 7));
          if (timeSlotEnd.hour != _lectureEndDates[timeSlot].hour) {
            timeSlotEnd = DateTime(
              timeSlotEnd.year,
              timeSlotEnd.month,
              timeSlotEnd.day,
              _lectureEndDates[timeSlot].hour,
              timeSlotEnd.minute,
            );
          }

          final bool startIsInTimeslot =
              timetableOccurrence.startTime.compareTo(timeSlotStart) >= 0 &&
                  timetableOccurrence.startTime.compareTo(timeSlotEnd) < 0;
          final bool endIsInTimeslot =
              timetableOccurrence.endTime.compareTo(timeSlotStart) > 0 &&
                  timetableOccurrence.endTime.compareTo(timeSlotEnd) <= 0;
          final bool timeSlotIsInBetween =
              timetableOccurrence.startTime.compareTo(timeSlotStart) < 0 &&
                  timetableOccurrence.endTime.compareTo(timeSlotEnd) > 0;

          if (startIsInTimeslot || endIsInTimeslot || timeSlotIsInBetween) {
            timeSlotOccurrences
                .addEntries([MapEntry(subject, timetableOccurrence)]);
          }
        }
      }
    }
    // create widget for each timetable occurrence - width is total width / amount of timetable occurrences
    for (final MapEntry<Subject, TimetableOccurrence> entry
        in timeSlotOccurrences.entries) {
      lecturesOfTimeSlot.add(
        _getTimetableOccurrenceWidget(
          length: timeSlotOccurrences.length,
          subject: entry.key,
          timetableOccurrence: entry.value,
          numberOfClass: timeSlot,
          weekday: weekday,
        ),
      );
    }

    // return lectures or empty timeslot
    if (lecturesOfTimeSlot.isNotEmpty) {
      return Row(
        children: lecturesOfTimeSlot,
      );
    }

    return _getEmptyTimeSlot(_calculateTimeSlotStart(weekday, timeSlot));
  }

  Widget _buildDefaultErrorState() => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(_loc.timetable_error),
      );

  Widget _getLectureTime(int index, height) => Container(
        width: _timeSlotWidth,
        height: height,
        color: lighterColor,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(startTimes[index]),
              Text(endTimes[index]),
            ],
          ),
        ),
      );

  // Returns the background color for the timetableOccurrence referring to the given subject
  Color _getBackgroundColorForSubjectAndOccurrence(
    Subject subject,
    TimetableOccurrence timetableOccurrence,
  ) {
    if (timetableOccurrence.exercise) {
      return Colors.white;
    } else {
      return subject.color;
    }
  }

  Widget _getTimetableOccurrenceWidget({
    int length = 1,
    int weekday,
    Subject subject,
    TimetableOccurrence timetableOccurrence,
    int numberOfClass,
  }) {
    final double width = _timeSlotWidth / length;
    final List<double> heights =
        _calculateHeights(numberOfClass, timetableOccurrence);
    final double timeSlotHeight =
        _isLongSlot(numberOfClass) ? longTimeSlotHeight : defaultTimeSlotHeight;

    return Column(
      children: [
        InkWell(
          onTap: _openSubjectOverviewScreen,
          child: Container(
            width: width,
            height: timeSlotHeight - heights[0] > 13 ? heights[0] : 67,
            color: _getTimeSlotColor(weekday),
          ),
        ),
        InkWell(
          onTap: () async =>
              _openTimetableOccurrenceScreen(subject, timetableOccurrence),
          child: Container(
            width: width,
            color: _getTimeSlotColor(weekday),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: lecturePadding),
              child: Container(
                height: heights[1] > 12 ? heights[1] : 12,
                decoration: BoxDecoration(
                  color: _getBackgroundColorForSubjectAndOccurrence(
                    subject,
                    timetableOccurrence,
                  ),
                  border: timetableOccurrence.exercise
                      ? Border.all(color: subject.color, width: 4)
                      : null,
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: heights[1] >= 36
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: AutoSizeText(
                                subject.shortName,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: useWhiteForeground(
                                    _getBackgroundColorForSubjectAndOccurrence(
                                      subject,
                                      timetableOccurrence,
                                    ),
                                  )
                                      ? const Color(0xffffffff)
                                      : const Color(0xff000000),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                minFontSize: 10,
                              ),
                            ),
                          ),
                          Expanded(
                            child: AutoSizeText(
                              timetableOccurrence.room,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: useWhiteForeground(
                                  _getBackgroundColorForSubjectAndOccurrence(
                                    subject,
                                    timetableOccurrence,
                                  ),
                                )
                                    ? const Color(0xffffffff)
                                    : const Color(0xff000000),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              minFontSize: 10,
                            ),
                          ),
                        ],
                      )
                    : Container(),
              ),
            ),
          ),
        ),
        InkWell(
          onTap: _openSubjectOverviewScreen,
          child: Container(
            width: width,
            height: timeSlotHeight - heights[2] > 13 ? heights[2] : 67,
            color: _getTimeSlotColor(weekday),
          ),
        ),
      ],
    );
  }

  Widget _addSubjectFab() => FloatingActionButton(
        onPressed: _addSubject,
        backgroundColor: Theme.of(context).primaryColor,
        tooltip: _loc.timetable_add_subject,
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      );

  Widget _getEmptyTimeSlot(DateTime timeSlotStartDate) => InkWell(
        onTap: () async =>
            _openAddingSubjectScreen(timeSlotStartDate: timeSlotStartDate),
        child: Container(
          width: _timeSlotWidth,
          // in DateTime Monday == 1, in our implementation Monday == 0
          color: _getTimeSlotColor(timeSlotStartDate.weekday - 1),
        ),
      );

  Future<void> showExportDialog() async => showDialog(
        context: context,
        builder: (ctx) => const ExportCalendarDialog(),
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
        .add(DiagnosticsProperty<bool>('calendarSelected', calendarSelected));
    properties.add(StringProperty('selectedCalendar', selectedCalendar));
  }
}

class CurrentTimeIndicatorPainter extends CustomPainter {
  CurrentTimeIndicatorPainter({
    @required this.controller,
    this.timeSlotWidth,
    this.timeSlotHeight,
    this.breakHeight,
    this.week,
  })  : assert(controller != null, 'Scroll controller must not be null'),
        _paint = Paint()..color = Colors.black;

  final ScrollController controller;
  final Paint _paint;
  final double timeSlotWidth;
  final double timeSlotHeight;
  final double breakHeight;
  final int week;

  @override
  void paint(Canvas canvas, Size size) {
    final DateTime now = DateTime.now();
    double height = -1;

    final int breakSlot = _isInBreakSlot(now);
    if (breakSlot != -1) {
      height = breakSlot * timeSlotHeight +
          breakSlot * breakHeight +
          breakHeight / 2 -
          controller.offset;
    }

    final double timeSlotOffset = _getTimeSlotOffset(now);
    if (timeSlotOffset != -1) {
      height = timeSlotOffset - controller.offset;
    }

    if (week != 999 ||
        now.weekday == DateTime.sunday ||
        now.isBefore(DateTime(now.year, now.month, now.day, 8, 14)) ||
        now.isAfter(DateTime(now.year, now.month, now.day, 20, 15)) ||
        height < 0) {
      return;
    }

    canvas
      ..drawCircle(Offset(timeSlotWidth * now.weekday, height), 4, _paint)
      ..drawLine(
        Offset(timeSlotWidth * now.weekday + 4, height),
        Offset(timeSlotWidth * now.weekday + timeSlotWidth, height),
        _paint,
      );
  }

  @override
  bool shouldRepaint(CurrentTimeIndicatorPainter oldDelegate) =>
      _paint.color != oldDelegate._paint.color;

  int _isInBreakSlot(DateTime time) {
    if (time.isAfter(DateTime(time.year, time.month, time.day, 9, 45)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 10))) {
      return 1;
    } else if (time
            .isAfter(DateTime(time.year, time.month, time.day, 11, 30)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 11, 45))) {
      return 2;
    } else if (time
            .isAfter(DateTime(time.year, time.month, time.day, 13, 15)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 13, 30))) {
      return 3;
    } else if (time.isAfter(DateTime(time.year, time.month, time.day, 15)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 15, 15))) {
      return 4;
    } else if (time
            .isAfter(DateTime(time.year, time.month, time.day, 16, 45)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 17))) {
      return 5;
    } else if (time
            .isAfter(DateTime(time.year, time.month, time.day, 18, 30)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 18, 45))) {
      return 6;
    } else {
      return -1;
    }
  }

  double _getTimeSlotOffset(DateTime time) {
    if (time.isAfter(DateTime(time.year, time.month, time.day, 8, 14)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 9, 46))) {
      return time
                  .difference(DateTime(time.year, time.month, time.day, 8, 15))
                  .inMinutes *
              (timeSlotHeight / 90) +
          breakHeight;
    } else if (time.isAfter(DateTime(time.year, time.month, time.day, 9, 59)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 11, 31))) {
      return time
                  .difference(DateTime(time.year, time.month, time.day, 10))
                  .inMinutes *
              (timeSlotHeight / 90) +
          timeSlotHeight +
          breakHeight * 2;
    } else if (time
            .isAfter(DateTime(time.year, time.month, time.day, 11, 44)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 13, 16))) {
      return time
                  .difference(DateTime(time.year, time.month, time.day, 11, 45))
                  .inMinutes *
              (timeSlotHeight / 90) +
          timeSlotHeight * 2 +
          breakHeight * 3;
    } else if (time
            .isAfter(DateTime(time.year, time.month, time.day, 13, 29)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 15, 01))) {
      return time
                  .difference(DateTime(time.year, time.month, time.day, 13, 30))
                  .inMinutes *
              (timeSlotHeight / 90) +
          timeSlotHeight * 3 +
          breakHeight * 4;
    } else if (time
            .isAfter(DateTime(time.year, time.month, time.day, 15, 14)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 16, 46))) {
      return time
                  .difference(DateTime(time.year, time.month, time.day, 15, 15))
                  .inMinutes *
              (timeSlotHeight / 90) +
          timeSlotHeight * 4 +
          breakHeight * 5;
    } else if (time
            .isAfter(DateTime(time.year, time.month, time.day, 16, 59)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 18, 31))) {
      return time
                  .difference(DateTime(time.year, time.month, time.day, 17))
                  .inMinutes *
              (timeSlotHeight / 90) +
          timeSlotHeight * 5 +
          breakHeight * 6;
    } else if (time
            .isAfter(DateTime(time.year, time.month, time.day, 18, 44)) &&
        time.isBefore(DateTime(time.year, time.month, time.day, 20, 16))) {
      return time
                  .difference(DateTime(time.year, time.month, time.day, 18, 45))
                  .inMinutes *
              (timeSlotHeight / 90) +
          timeSlotHeight * 6 +
          breakHeight * 7;
    } else {
      return -1;
    }
  }
}
