import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/calendar/calendar_state.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/helpers/notifications_helper.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/screens/calendar/calendar.dart';
import 'package:oth_app/screens/calendar/calendar_search_delegate.dart';
import 'package:oth_app/widgets/calendar/event_category_dialog.dart';
import 'package:oth_app/widgets/calendar/event_list_tile.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CalendarOverviewScreen extends StatefulWidget {
  const CalendarOverviewScreen({Key key}) : super(key: key);

  static const routeName = '/calendar-overview-screen';

  @override
  State<CalendarOverviewScreen> createState() => _CalendarOverviewScreenState();
}

class _CalendarOverviewScreenState extends State<CalendarOverviewScreen> {
  final _calendarDayColor = const Color.fromRGBO(196, 196, 196, 1);
  final _secondEventTileColor = const Color.fromRGBO(224, 224, 224, 1);

  final List<Event> _eventsOfMonth = [];
  final Map<int, List<Event>> _eventsMappedToDays = {};
  final Map<int, double> _scrollingOffsets = {};

  AppLocalizations _loc;
  Completer<void> _refreshCompleter;
  DateTime _selectedDate;
  ScrollController _scrollController;
  List<Event> _allEvents;
  List<String> _filters;
  List<PendingNotificationRequest> activeNotifications;
  List<String> notificationTitle;

  @override
  void initState() {
    unawaited(_getNotificationNames());
    _refreshCompleter = Completer<void>();
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime.utc(now.year, now.month, now.day, 12);
    _scrollController = ScrollController();
    notificationTitle = <String>[];
  }

  Future<void> _refresh() async {
    BlocProvider.of<CalendarBloc>(context).add(UpdateCalendar());
    return _refreshCompleter.future;
  }

  void _setNewDate(DateTime newDate) {
    setState(() {
      _selectedDate = newDate;
    });
    if (_selectedDate.month != newDate.month) {
      _setEventsOfMonth();
      _setScrollingOffsetsAndGroupedEvents();
    }
  }

  void _setInitialScrollingOffset() {
    if (_scrollingOffsets.isNotEmpty) {
      for (var i = _selectedDate.day; i <= _scrollingOffsets.keys.last; i++) {
        if (_scrollingOffsets[i] != null) {
          _scrollController =
              ScrollController(initialScrollOffset: _scrollingOffsets[i]);
          break;
        }
      }
    }
  }

  Future<void> _openSearchScreen() async {
    await showSearch(context: context, delegate: CalendarSearchDelegate());
  }

  Future<void> _showFilterDialog() async => showDialog(
        context: context,
        builder: (ctx) => EventCategoryDialog(
          selectedDate: _selectedDate,
        ),
      );

  void _scrollToOffset([double offset]) {
    // check if offset is given
    if (offset == null) {
      // scroll to cached offset of selected day
      double offsetValue;
      // check if there are stored offsets for the current month
      if (_scrollingOffsets != null && _scrollingOffsets.isNotEmpty) {
        // check if there is an offset stored later then the currently selected
        // day
        if (_selectedDate.day <= _scrollingOffsets.keys.last) {
          for (var i = _selectedDate.day;
              i <= _scrollingOffsets.keys.last;
              i++) {
            // scroll to the next stored offset or to max extent of the list
            offsetValue = _scrollingOffsets[i];
            if (offsetValue != null) {
              // check if offset is too high
              if (offsetValue < _scrollController.position.maxScrollExtent) {
                _scrollController.jumpTo(offsetValue);
              } else {
                _scrollController
                    .jumpTo(_scrollController.position.maxScrollExtent);
              }
              break;
            }
          }
        } else {
          // scroll to the offset stored before the currently selected day
          for (var i = _selectedDate.day;
              i >= _scrollingOffsets.keys.first;
              i--) {
            offsetValue = _scrollingOffsets[i];
            if (offsetValue != null) {
              // check if offset is too high
              if (offsetValue < _scrollController.position.maxScrollExtent) {
                _scrollController.jumpTo(offsetValue);
              } else {
                _scrollController
                    .jumpTo(_scrollController.position.maxScrollExtent);
              }
              break;
            }
          }
        }
      }
    } else {
      _scrollController.jumpTo(offset);
    }
  }

  void _setEventsOfMonth() {
    // clear current list of events
    _eventsOfMonth.clear();
    for (final event in _allEvents) {
      if (event.startTime.year == _selectedDate.year &&
              event.startTime.month == _selectedDate.month ||
          event.endTime.year == _selectedDate.year &&
              event.endTime.month == _selectedDate.month &&
              event.endTime.difference(event.startTime).inHours > 24 ||
          event.endTime.isAfter(_selectedDate) &&
              event.startTime.isBefore(_selectedDate)) {
        if (_filters != null) {
          if (event.categories.any((category) => _filters.contains(category))) {
            _eventsOfMonth.add(event);
          }
        } else {
          _eventsOfMonth.add(event);
        }
      }
    }
  }

  int _getDaysOfMonth() =>
      DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day;

  void _setScrollingOffsetsAndGroupedEvents() {
    _scrollingOffsets.clear();
    _eventsMappedToDays.clear();
    if (_eventsOfMonth.isNotEmpty) {
      var offset = 0.0;
      const listTileHeight = 68;
      _scrollingOffsets.addAll({1: offset});

      for (var i = 1; i <= _getDaysOfMonth(); i++) {
        final eventsOfDay = <Event>[];
        for (final event in _eventsOfMonth) {
          if (event.startTime.month == _selectedDate.month &&
              event.endTime.month == _selectedDate.month) {
            // same month
            if (event.startTime.day <= i &&
                event.endTime.day >= (event.isAllDay ? i + 1 : i)) {
              if (!(event.startTime.day != i &&
                  event.endTime.day == i &&
                  event.endTime.hour < 7)) {
                eventsOfDay.add(event);
              }
            }
          } else {
            // monthly overlapping
            if ((event.endTime.month - _selectedDate.month).abs() >= 1) {
              // everyday of the month
              if (event.startTime.month == _selectedDate.month) {
                if (event.startTime.day <= i) {
                  eventsOfDay.add(event);
                }
              } else {
                eventsOfDay.add(event);
              }
            } else {
              // only specific days of month
              if (event.endTime.day >= (event.isAllDay ? i + 1 : i)) {
                eventsOfDay.add(event);
              }
            }
          }
        }

        if (eventsOfDay.isNotEmpty) {
          offset += eventsOfDay.length * listTileHeight + 42;
          _scrollingOffsets.addAll({i + 1: offset});
          _eventsMappedToDays.addAll({i: eventsOfDay});
        } else {
          _scrollingOffsets
            ..remove(offset)
            ..addAll({i + 1: offset});
        }
      }
    }
  }

  Widget _buildAppBar() => AppBar(
        title: Text(_loc.calendar_overview_title),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: _loc.calendar_overview_tooltip_search,
            onPressed: _openSearchScreen,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: _loc.calendar_overview_tooltip_filter_list,
            onPressed: _showFilterDialog,
          )
        ],
      );

  Widget _buildCardWithEventTiles(List<Event> eventsOfDay) {
    final eventTiles = <EventTile>[];
    bool roundedCorners;
    for (var i = 0; i < eventsOfDay.length; i++) {
      // Rounded corners for last event tile
      roundedCorners = i + 1 == eventsOfDay.length;
      // different color for every 2nd event
      final eventTileColor = (i.isOdd) ? _secondEventTileColor : Colors.white;
      if (activeNotifications != null) {
        if (notificationTitle.contains(eventsOfDay[i].eventId)) {
          eventsOfDay[i].isNotificationSet = true;
        }
        eventTiles.add(
          EventTile(
            color: eventTileColor,
            event: eventsOfDay[i],
            roundedCorners: roundedCorners,
            activeNotifications: activeNotifications,
          ),
        );
      }
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 3),
      child: Card(
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 26),
          child: Column(children: eventTiles),
        ),
      ),
    );
  }

  Widget _buildCardWithNameOfDay(int day) => Padding(
        padding: const EdgeInsets.only(top: 5.5, left: 7),
        child: SizedBox(
          width: MediaQuery.of(context).size.width,
          height: 42,
          child: Card(
            elevation: 5,
            color: Theme.of(context).primaryColor,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 7),
              child: Text(
                getLocalizedWeekdayByIndex(
                  context,
                  DateTime(_selectedDate.year, _selectedDate.month, day)
                          .weekday -
                      1,
                ),
                style: const TextStyle(
                  fontSize: 16,
                  letterSpacing: 1.2,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildCircleWithDayNumber(int day) => SizedBox(
        height: 50,
        width: 50,
        child: Card(
          elevation: 5,
          color: _calendarDayColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          child: Align(
            child: Text(
              day.toString(),
              semanticsLabel: '${_loc.calendar_overview_details_of} '
                  '$day.${_selectedDate.month}.${_selectedDate.year}',
              style: const TextStyle(fontSize: 18),
            ),
          ),
        ),
      );

  Widget _buildSingleEventBlock(int day, List<Event> eventsOfDay) => Stack(
        children: <Widget>[
          // Card with events of day
          _buildCardWithEventTiles(eventsOfDay),
          // Divider inform of the day name
          _buildCardWithNameOfDay(day),
          // Divider inform of the day
          _buildCircleWithDayNumber(day)
        ],
      );

  Widget _buildCalendarLoadingState() => Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            LoadingIndicator(context).get(),
            const SizedBox(
              height: 10,
            ),
            Text(
              _loc.calendar_overview_loading_events,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      );

  Widget _buildCalendarLoadedState() {
    _setInitialScrollingOffset();
    final List<MapEntry> entries = _eventsMappedToDays.entries.toList();
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: ListView.builder(
          controller: _scrollController,
          itemCount: entries.length,
          itemBuilder: (ctx, index) => _buildSingleEventBlock(
            entries[index].key,
            entries[index].value,
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultErrorState() => RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
                child: Center(
                  child: Text(
                    _loc.calendar_overview_loading_error,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              CircleAvatar(
                radius: 28,
                backgroundColor: Color(int.parse('0xffcfd1d1')),
                child: IconButton(
                  icon: const Icon(
                    Icons.refresh_outlined,
                    size: 30,
                    color: Colors.black,
                  ),
                  tooltip: _loc.calendar_overview_loading_error_tooltip_refresh,
                  onPressed: _refresh,
                ),
              )
            ],
          ),
        ),
      );

  /// Shows a alert, that our backend currently does not work
  /// correctly and therefore the calendar does not work
  Future<void> _showServerProblemsAlert() async {
    final okayButton = TextButton(
      child: Text(_loc.calendar_overview_loading_server_error_dialog_okay),
      onPressed: () async {
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
    );

    final alert = AlertDialog(
      title: Text(_loc.calendar_overview_loading_server_error_dialog_title),
      content: Text(
        _loc.calendar_overview_loading_server_error_dialog_content,
      ),
      actions: [okayButton],
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return alert;
        },
      );
    });
  }

  Widget buildUiOnState(BuildContext context, CalendarState state) {
    if (state is CalendarLoading) {
      return _buildCalendarLoadingState();
    } else if (state is CalendarLoaded) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      _allEvents = state.events;
      _filters = state.filters;
      _setEventsOfMonth();
      _setScrollingOffsetsAndGroupedEvents();
      return _buildCalendarLoadedState();
    } else if (state is CalendarLoadingError) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      unawaited(_showServerProblemsAlert());
      return _buildDefaultErrorState();
    } else if (state is CalendarUninitialized) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _buildDefaultErrorState();
    } else {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _buildDefaultErrorState();
    }
  }

  Future<void> _getPendingNotifications() async {
    activeNotifications =
        await getLocalNotificationsPlugin().pendingNotificationRequests();
    //return;
  }

  Future<void> _getNotificationNames() async {
    await _getPendingNotifications().whenComplete(() {
      for (final element in activeNotifications) {
        final Map<String, dynamic> jsonPayload = json.decode(element.payload);
        notificationTitle.add(Event.fromJson(jsonPayload['event']).eventId);
      }
    });
    setState(() {});
  }

  Future<bool> _onWillPop() async {
    Navigator.of(context).popUntil((route) => route.isFirst);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: _buildAppBar(),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(5, 5, 5, 0),
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: Column(
              children: <Widget>[
                Calendar(
                  scrollToOffset: _scrollToOffset,
                  selectedDateCallback: _setNewDate,
                ),
                BlocConsumer(
                  bloc: BlocProvider.of<CalendarBloc>(context),
                  builder: buildUiOnState,
                  listener: buildUiOnState,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<PendingNotificationRequest>(
          'activeNotifications',
          activeNotifications,
        ),
      )
      ..add(IterableProperty<String>('notificationTitle', notificationTitle));
  }
}
