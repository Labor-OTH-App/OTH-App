import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/events/events_bloc.dart';
import 'package:oth_app/blocs/events/events_event.dart';

class DataHelper {
  static void initBlocs(BuildContext context) async {
    _initData(context);
    _initCalendar(context);
  }

  static void _initData(BuildContext context) {
    DataBloc dataBloc = BlocProvider.of<DataBloc>(context);
    dataBloc.add(InitData());
  }

  static void _initCalendar(BuildContext context) {
    DateTime now = DateTime.now();
    BlocProvider.of<EventsBloc>(context).add(LoadAllEvents(DateTime.utc(now.year, now.month, now.day, 12)));
    BlocProvider.of<CalendarBloc>(context).add(ChangeMonth());
  }
}