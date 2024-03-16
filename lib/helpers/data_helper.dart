import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_event.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/calendar_event/calendar_event_bloc.dart';
import 'package:oth_app/blocs/calendar_event/calendar_event_event.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/election_bloc.dart';
import 'package:oth_app/blocs/election/election_event.dart';
import 'package:oth_app/blocs/faculty/faculty_bloc.dart';
import 'package:oth_app/blocs/faculty/faculty_event.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_bloc_dart.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_event.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/news_feed/feed_selector_bloc.dart';
import 'package:oth_app/blocs/news_feed/feed_selector_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/blocs/useful_links/useful_links_bloc.dart';
import 'package:oth_app/blocs/useful_links/useful_links_event.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/helpers/clear_stores.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/repositories/faculty_repository.dart';

Future<void> initBlocs(BuildContext context) async =>
    resetStoresAfterNewVersion().then((_) {
      _initData(context);
      _initNewsFeed(context);
      _initFeedSelector(context);
      _initCalendar(context);
      _initTimetable(context);
      _initRoomFinder(context);
      _initNearestRoomFinder(context);
      _initJobMarket(context);
      _initCanteenPlan(context);
      _initFacultyBloc(context);
      _initBusConnectionPlan(context);
      _initCandidateBloc(context);
      _initElection(context);
      _initFeatureButtonOrderBloc(context);
      _initPushNotificationBloc(context);
      _initUsefulLinksBloc(context);

      //_initLocation(context);
      loadSelectedFacultyDetails(context);
    });

void _initData(BuildContext context) {
  BlocProvider.of<CalendarEventBloc>(context).add(InitCalendarEvent());
}

void _initNewsFeed(BuildContext context) {
  BlocProvider.of<NewsFeedBloc>(context).add(InitNewsFeed());
}

void _initFeedSelector(BuildContext context) {
  BlocProvider.of<FeedSelectorBloc>(context).add(InitFeedSelector());
}

void _initCalendar(BuildContext context) {
  BlocProvider.of<CalendarBloc>(context).add(InitCalendar());
}

void _initTimetable(BuildContext context) {
  BlocProvider.of<TimetableBloc>(context).add(InitTimetable());
}

void _initJobMarket(BuildContext context) {
  BlocProvider.of<JobMarketBloc>(context).add(InitJobMarket());
}

void _initRoomFinder(BuildContext context) {
  BlocProvider.of<RoomFinderBloc>(context).add(InitRoomFinder());
}

void _initNearestRoomFinder(BuildContext context) {
  BlocProvider.of<NearestRoomFinderBloc>(context).add(InitNearestRoomFinder());
}

void _initCanteenPlan(BuildContext context) {
  BlocProvider.of<CanteenPlanBloc>(context).add(InitCanteenPlan());
}

void _initFacultyBloc(BuildContext context) {
  BlocProvider.of<FacultyBloc>(context).add(InitFaculty());
}

void _initBusConnectionPlan(BuildContext context) {
  BlocProvider.of<BusConnectionPlanBloc>(context).add(InitBusConnectionPlan());
}

void _initCandidateBloc(BuildContext context) {
  BlocProvider.of<CandidateBloc>(context).add(InitCandidate());
}

void _initElection(BuildContext context) {
  BlocProvider.of<ElectionBloc>(context).add(InitElection());
}

void _initFeatureButtonOrderBloc(BuildContext context) {
  BlocProvider.of<FeatureButtonOrderBloc>(context)
      .add(InitFeatureButtonOrder());
}

void _initPushNotificationBloc(BuildContext context) {
  BlocProvider.of<PushNotificationBloc>(context)
      .add(InitPushNotification(context));
}

void _initUsefulLinksBloc(BuildContext context) {
  BlocProvider.of<UsefulLinksBloc>(context).add(InitLinks());
}

Future<void> loadSelectedFacultyDetails(BuildContext context) async {
  final faculties = await FacultyStore.instance.getAll();
  final detailedFaculties = <Faculty>[];
  for (final faculty in faculties) {
    if (faculty.selectedInFeed) {
      final detailedFaculty =
          await FacultyRepository.instance.getFacultyById(faculty.identifier);
      detailedFaculty.selectedInFeed = true;
      detailedFaculties.add(detailedFaculty);
    } else {
      faculty
        ..professors = null
        ..semesters = null;
      detailedFaculties.add(faculty);
    }
  }
  await FacultyStore.instance
      .update(detailedFaculties, saveFeedSelection: false);
}
