import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';

class DataHelper {
  static void initBlocs(BuildContext context) async {
    _initData(context);
    _initCalendar(context);
    _initJobMarket(context);
  }

  static void _initData(BuildContext context) {
    DataBloc dataBloc = BlocProvider.of<DataBloc>(context);
    dataBloc.add(InitData());
  }

  static void _initCalendar(BuildContext context) {
    BlocProvider.of<CalendarBloc>(context).add(InitCalendar());
  }

  static void _initJobMarket(BuildContext context) {
    JobMarketBloc jobMarketBloc = BlocProvider.of<JobMarketBloc>(context);
    jobMarketBloc.add(InitJobMarket());
  }
}