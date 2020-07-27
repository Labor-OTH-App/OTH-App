import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';

class DataHelper {
  static void initBlocs(BuildContext context) async {
    _initData(context);
    _initCalendar(context);
    _initRoomFinder(context);
  }

  static void _initData(BuildContext context) {
    DataBloc dataBloc = BlocProvider.of<DataBloc>(context);
    dataBloc.add(InitData());
  }

  static void _initCalendar(BuildContext context) {
    BlocProvider.of<CalendarBloc>(context).add(InitCalendar());
  }

  static void _initRoomFinder(BuildContext context) {
    BlocProvider.of<RoomFinderBloc>(context).add(InitRoomFinder());
  }
}