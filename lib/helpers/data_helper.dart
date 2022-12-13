import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_event.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/election_bloc.dart';
import 'package:oth_app/blocs/election/election_event.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_bloc_dart.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_event.dart';
import 'package:oth_app/blocs/lecture/lecture_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_event.dart';
import 'package:oth_app/blocs/location/location_bloc.dart';
import 'package:oth_app/blocs/location/location_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_event.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/helpers/clear_stores.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/repositories/faculty_repository.dart';

class DataHelper {
  static void initBlocs(BuildContext context) async {
    await ClearStores.resetStoresAfterNewVersion();

    _initData(context);
    _initMetaData(context);
    _initNewsFeed(context);
    _initCalendar(context);
    _initTimetable(context);
    _initRoomFinder(context);
    _initNearestRoomFinder(context);
    _initJobMarket(context);
    _initCanteenPlan(context);
    _initLectureBloc(context);
    _initBusConnectionPlan(context);
    _initCandidateBloc(context);
    _initElection(context);
    _initFeatureButtonOrderBloc(context);
    _initPushNotificationBloc(context);
    //_initLocation(context);
    loadSelectedFacultyDetails(context);
  }

  static void _initData(BuildContext context) {
    BlocProvider.of<DataBloc>(context).add(InitData());
  }

  static void _initMetaData(BuildContext context) {
    BlocProvider.of<MetaDataBloc>(context).add(InitMetaData());
  }

  static void _initNewsFeed(BuildContext context) {
    BlocProvider.of<NewsFeedBloc>(context).add(InitNewsFeed());
  }

  static void _initCalendar(BuildContext context) {
    BlocProvider.of<CalendarBloc>(context).add(InitCalendar());
  }

  static void _initTimetable(BuildContext context) {
    BlocProvider.of<TimetableBloc>(context).add(InitTimetable());
  }

  static void _initJobMarket(BuildContext context) {
    BlocProvider.of<JobMarketBloc>(context).add(InitJobMarket());
  }

  static void _initRoomFinder(BuildContext context) {
    BlocProvider.of<RoomFinderBloc>(context).add(InitRoomFinder());
  }

   static void _initNearestRoomFinder(BuildContext context) {
    BlocProvider.of<NearestRoomFinderBloc>(context)
        .add(InitNearestRoomFinder());
  }

  static void _initLocation(BuildContext context) {
    BlocProvider.of<LocationBloc>(context).add(InitLocation());
  }

  //static void _initLocation(BuildContext context) {
   // BlocProvider.of<LocationBloc>(context).add(InitLocation());
  //}

  static void _initCanteenPlan(BuildContext context) {
    BlocProvider.of<CanteenPlanBloc>(context).add(InitCanteenPlan());
  }

  static void _initLectureBloc(BuildContext context) {
    BlocProvider.of<LectureBloc>(context).add(InitLecture());
  }

  static void _initBusConnectionPlan(BuildContext context) {
    BlocProvider.of<BusConnectionPlanBloc>(context)
        .add(InitBusConnectionPlan());
  }

  static void _initCandidateBloc(BuildContext context) {
    BlocProvider.of<CandidateBloc>(context).add(InitCandidate());
  }

  static void _initElection(BuildContext context) {
    BlocProvider.of<ElectionBloc>(context).add(InitElection());
  }

  static void _initFeatureButtonOrderBloc(BuildContext context) {
    BlocProvider.of<FeatureButtonOrderBloc>(context)
        .add(InitFeatureButtonOrder());
  }

  static void _initPushNotificationBloc(BuildContext context) {
    BlocProvider.of<PushNotificationBloc>(context)
        .add(InitPushNotification(context));
  }

  static void loadSelectedFacultyDetails(BuildContext context) async {
    List<Faculty> faculties = await FacultyStore.instance.getAll();
    List<Faculty> detailedFaculties = [];
    for (Faculty f in faculties) {
      if (f.selectedInFeed) {
        Faculty faculty =
            await FacultyRepository.instance.getFacultyById(f.identifier);
        faculty.selectedInFeed = true;
        detailedFaculties.add(faculty);
      } else {
        f.professors = null;
        f.semesters = null;
        detailedFaculties.add(f);
      }
    }
    await FacultyStore.instance
        .update(detailedFaculties, saveFeedSelection: false);
  }
}
