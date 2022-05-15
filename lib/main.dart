import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/election_bloc.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_bloc_dart.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_bloc.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/university_room/room_bloc.dart';
import 'package:oth_app/firebase_options.dart';
import 'package:oth_app/config/debug_config.dart';
import 'package:oth_app/helpers/data_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/helpers/election_informations/election_information_helper.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/models/timetable/timetable_occurrence_screen_arguments.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/repositories/election_repository.dart';
import 'package:oth_app/screens/bus_connection/bus_connection_overview_screen.dart';
import 'package:oth_app/screens/calendar/calendar_overview_screen.dart';
import 'package:oth_app/screens/calendar/event_detail_screen.dart';
import 'package:oth_app/screens/canteen/canteen_screen.dart';
import 'package:oth_app/screens/election/candidate_detail_screen.dart';
import 'package:oth_app/screens/election/candidate_favorites_screen.dart';
import 'package:oth_app/screens/election/candidate_overview_screen.dart';
import 'package:oth_app/screens/election/election_informations_screen.dart';
import 'package:oth_app/screens/election/election_overview_screen.dart';
import 'package:oth_app/screens/first_config/first_config_screen.dart';
import 'package:oth_app/screens/info/acknowledgements_screen.dart';
import 'package:oth_app/screens/info/copyright_screen.dart';
import 'package:oth_app/screens/info/dsgvo_statement_screen.dart';
import 'package:oth_app/screens/info/feedback_screen.dart';
import 'package:oth_app/screens/info/info_screen.dart';
import 'package:oth_app/screens/info/useful_links_screen.dart';
import 'package:oth_app/screens/job_market/job_item_detail_screen.dart';
import 'package:oth_app/screens/pdf_from_data_screen.dart';
import 'package:oth_app/screens/canteen/canteen_screen.dart';
import 'package:oth_app/screens/first_config/first_config_screen.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/screens/job_market/job_market_screen.dart';
import 'package:oth_app/screens/news_feed/rss_feed_screen.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_detail_rooms_screen.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_overview_screen.dart';
import 'package:oth_app/screens/settings/notifications_screen.dart';
import 'package:oth_app/screens/settings/settings_screen.dart';
import 'package:oth_app/screens/timetable/add_subject_screen.dart';
import 'package:oth_app/screens/timetable/subjects_overview_screen.dart';
import 'package:oth_app/screens/timetable/timetable_occurrence_screen.dart';
import 'package:oth_app/screens/timetable/timetable_screen.dart';
import 'package:oth_app/widgets/reorderable_feature_widget.dart';
import 'package:provider/provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_detail_rooms_screen.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_overview_screen.dart';
import 'package:oth_app/screens/pdf_from_url_screen.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/screens/job_market/job_market_screen.dart';
import 'package:oth_app/screens/info/dsgvo_statement_screen.dart';
import 'package:oth_app/screens/info/feedback_screen.dart';
import 'package:oth_app/screens/webview_screen.dart';
import 'package:oth_app/screens/news_feed/rss_feed_screen.dart';
import 'package:oth_app/screens/info/copyright_screen.dart';
import 'package:oth_app/screens/info/acknowledgements_screen.dart';
import 'package:oth_app/screens/settings/notifications_screen.dart';
import 'package:oth_app/screens/settings/settings_screen.dart';
import 'package:rxdart/rxdart.dart';

import 'blocs/bus_connection/bus_connection_bloc.dart';
import 'helpers/colors_helper.dart';
import 'models/election/election_info.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Streams are created so that app can respond to notification-related events since the plugin is initialised in the `main` function
final BehaviorSubject<ReceivedNotification> didReceiveLocalNotificationSubject =
    BehaviorSubject<ReceivedNotification>();

final BehaviorSubject<String> selectNotificationSubject =
    BehaviorSubject<String>();

class ReceivedNotification {
  final int id;
  final String title;
  final String body;
  final String payload;

  ReceivedNotification(
      {@required this.id,
      @required this.title,
      @required this.body,
      @required this.payload});
}

class CustomPageViewScrollPhysics extends ScrollPhysics {
  const CustomPageViewScrollPhysics({ScrollPhysics parent})
      : super(parent: parent);

  @override
  CustomPageViewScrollPhysics applyTo(ScrollPhysics ancestor) {
    return CustomPageViewScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  SpringDescription get spring => const SpringDescription(
        mass: 80,
        stiffness: 100,
        damping: 1,
      );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Android initialization settings of local notifications
  var initializationSettingsAndroid =
      const AndroidInitializationSettings('app_icon');

  // iOS initialization settings of local notifications
  var initializationSettingsIOS = IOSInitializationSettings(
      onDidReceiveLocalNotification:
          (int id, String title, String body, String payload) async {
    didReceiveLocalNotificationSubject.add(ReceivedNotification(
        id: id, title: title, body: body, payload: payload));
  });

  // initialize the settings
  var initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid, iOS: initializationSettingsIOS);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings,
      onSelectNotification: (String payload) async {
    selectNotificationSubject.add(payload);
  });

  // initialize firebase app (necessary for push notifications)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // restrict the app orientation to portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) => runApp(const OthApp()));
}

class OthApp extends StatelessWidget {
  const OthApp({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => Config(),
        ),
        BlocProvider<DataBloc>(create: (context) => DataBloc()),
        BlocProvider<MetaDataBloc>(create: (context) => MetaDataBloc()),
        BlocProvider<CalendarBloc>(create: (context) => CalendarBloc()),
        BlocProvider<RoomFinderBloc>(create: (context) => RoomFinderBloc()),
        BlocProvider<JobMarketBloc>(create: (context) => JobMarketBloc()),
        BlocProvider<TimetableBloc>(create: (context) => TimetableBloc()),
        BlocProvider<NewsFeedBloc>(create: (context) => NewsFeedBloc()),
        BlocProvider<CanteenPlanBloc>(create: (context) => CanteenPlanBloc()),
        BlocProvider<CandidateBloc>(create: (context) => CandidateBloc()),
        BlocProvider<BusConnectionPlanBloc>(
            create: (context) => BusConnectionPlanBloc()),
        BlocProvider<LectureBloc>(create: (context) => LectureBloc()),
        BlocProvider<RoomBloc>(create: (context) => RoomBloc()),
        BlocProvider<ElectionBloc>(create: (context) => ElectionBloc()),
        BlocProvider<FeatureButtonOrderBloc>(create: (context) => FeatureButtonOrderBloc()),
        BlocProvider<PushNotificationBloc>(create: (_) => PushNotificationBloc()),
      ],
      child: Shortcuts(
        shortcuts: <LogicalKeySet, Intent>{
          LogicalKeySet(LogicalKeyboardKey.select): const ActivateIntent(),
        },
        child: MaterialApp(
          title: "OTH APP",
          showSemanticsDebugger: false,
          theme: ThemeData(
            primaryColor: ColorsHelper.PRIMARY_COLOR,
            colorScheme: ColorScheme.fromSwatch(
                    primarySwatch: ColorsHelper.PRIMARY_SWATCH)
                .copyWith(secondary: ColorsHelper.SECONDARY_COLOR),
            buttonTheme: ButtonThemeData(
              buttonColor: Theme.of(context).colorScheme.secondary,
              textTheme: ButtonTextTheme.primary,
            ),
            canvasColor: ColorsHelper.CANVAS_COLOR,
            focusColor: ColorsHelper.FOCUS_COLOR,
            fontFamily: 'ABeeZee',
          ),
          home: const HomeScreen(),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [
            Locale('de', 'DE'),
          ],
          onGenerateRoute: (settings) {
            final arguments = settings.arguments;
            switch (settings.name) {
              case EventDetailScreen.routeName:
                if (arguments is Event) {
                  return MaterialPageRoute(
                    builder: (context) {
                      return EventDetailScreen(
                        event: arguments,
                      );
                    },
                  );
                } else {
                  // TODO: throw error
                  return null;
                }
                break;
              default:
                return null;
            }
          },
          routes: {
            HomeScreen.routeName: (ctx) => const HomeScreen(),
            CalendarOverviewScreen.routeName: (ctx) =>
                const CalendarOverviewScreen(),
            BusConnectionOverviewScreen.routeName: (ctx) =>
                const BusConnectionOverviewScreen(),
            CanteenOverviewScreen.routeName: (ctx) =>
                const CanteenOverviewScreen(),
            FirstConfigScreen.routeName: (ctx) => const FirstConfigScreen(),
            CopyrightScreen.routeName: (ctx) => const CopyrightScreen(),
            DsgvoStatementScreen.routeName: (ctx) =>
                const DsgvoStatementScreen(),
            AcknowledgementsScreen.routeName: (ctx) =>
                const AcknowledgementsScreen(),
            NotificationsScreen.routeName: (ctx) => const NotificationsScreen(),
            FeedbackScreen.routeName: (ctx) => const FeedbackScreen(),
            SettingsScreen.routeName: (ctx) => const SettingsScreen(),
            RssFeedScreen.routeName: (ctx) => const RssFeedScreen(),
            WebviewScreen.routeName: (ctx) =>
                const WebviewScreen(),
            RoomFinderOverviewScreen.routeName: (ctx) =>
                const RoomFinderOverviewScreen(),
            RoomFinderDetailRoomsScreen.routeName: (ctx) =>
                const RoomFinderDetailRoomsScreen(),
            JobMarketScreen.routeName: (ctx) => const JobMarketScreen(),
            JobMarketFavoritesScreen.routeName: (ctx) =>
                const JobMarketFavoritesScreen(),
            JobItemDetailScreen.routeName: (ctx) => const JobItemDetailScreen(),
            PdfFromUrlScreen.routeName: (ctx) =>
                const PdfFromUrlScreen(),
            PdfFromDataScreen.routeName: (ctx) =>
                const PdfFromDataScreen(),
            TimetableScreen.routeName: (ctx) => const TimetableScreen(),
            SubjectsOverviewScreen.routeName: (ctx) =>
                const SubjectsOverviewScreen(),
            AddSubjectScreen.routeName: (ctx) => const AddSubjectScreen(),
            TimetableOccurrenceScreen.routeName: (ctx) =>
                const TimetableOccurrenceScreen(),
            InfoScreen.routeName: (ctx) => const InfoScreen(),
            UsefulLinksScreen.routeName: (ctx) => const UsefulLinksScreen(),
            ElectionOverviewScreen.routeName: (ctx) =>
                const ElectionOverviewScreen(),
            ElectionInformationScreen.routeName: (ctx) =>
                const ElectionInformationScreen(),
            CandidateOverviewScreen.routeName: (ctx) =>
                const CandidateOverviewScreen(),
            CandidateFavoritesScreen.routeName: (ctx) =>
                const CandidateFavoritesScreen(),
            CandidateDetailScreen.routeName: (ctx) =>
                const CandidateDetailScreen(),
          },
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  static const routeName = "/home-screen";

  const HomeScreen({Key key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

PageController controller = PageController(initialPage: 0);

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  StreamSubscription<String> _selectListener;
  StreamSubscription<ReceivedNotification> _didReceiveListener;

  @override
  void initState() {
    DataHelper.initBlocs(context);
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _didReceiveListener = didReceiveLocalNotificationSubject.stream
        .listen((ReceivedNotification receivedNotification) async {
      await showDialog(
        context: context,
        builder: (BuildContext context) => CupertinoAlertDialog(
          title: receivedNotification.title != null
              ? Text(receivedNotification.title)
              : null,
          content: receivedNotification.body != null
              ? Text(receivedNotification.body)
              : null,
          actions: [
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text('Ok'),
              onPressed: () async {
                Navigator.of(context, rootNavigator: true).pop();
                goToScreenAfterNotification(receivedNotification.payload);
              },
            )
          ],
        ),
      );
    });
    _selectListener =
        selectNotificationSubject.stream.listen((String payload) async {
      goToScreenAfterNotification(payload);
    });
  }

  /*
  Homepage isn't refreshing
  (needed for election request when error occurred at first time)
   */
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.resumed:
        int currentPage = controller.page.toInt();
        controller = PageController(initialPage: currentPage);
        setState(() {});
        break;
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.paused:
        break;
    }
  }

  void goToScreenAfterNotification(String payload) async {
    if (payload != null && payload != "") {
      Map<String, dynamic> jsonPayload = json.decode(payload);

      Navigator.of(context).popUntil((route) => route.isFirst);

      if (jsonPayload.containsKey("event")) {
        AppLogger.d("Received Event Payload.");
        Navigator.pushNamed(context, CalendarOverviewScreen.routeName);
        Navigator.pushNamed(context, EventDetailScreen.routeName,
            arguments: Event.fromJson(jsonPayload["event"]));
      } else if (jsonPayload.containsKey("timetableOccurrence") &&
          jsonPayload.containsKey("subject")) {
        AppLogger.d("Received TimetableOccurrence Payload.");
        Navigator.pushNamed(context, TimetableScreen.routeName);
        Navigator.pushNamed(context, TimetableOccurrenceScreen.routeName,
            arguments:
                TimetableOccurrenceScreenArguments.fromJson(jsonPayload));
      } else if (jsonPayload.containsKey("elections")) {
        AppLogger.d("Received Election Payload.");
        Navigator.pushNamed(context, ElectionOverviewScreen.routeName);
      } else {
        AppLogger.d("Unknown payload received:" + payload);
      }
    } else {
      AppLogger.d("No notification payload received.");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _selectListener.cancel();
    _didReceiveListener.cancel();
    super.dispose();
  }

  /// Checks whether there are currently elections and displays the election button if data from the backend is provided
  /// Note: In debug mode you can (de)activate the election button in the debug_config.dart
  Widget _buildElectionButton() {
    ElectionRepository electionRepository = ElectionRepository.instance;
    return FutureBuilder(
        future: electionRepository.fetchElectionInfo(),
        builder: (context, AsyncSnapshot<ElectionInfo> snapshot) {
          if (snapshot.hasData) {
            DateTime dateNow = DateTime.now();
            ElectionInfo electionInfo = snapshot.data;

            if (ElectionInformationHelper.isElectionInTime(
                    electionInfo, dateNow) ||
                (DebugConfig.activeElectionScreenInDebug(kReleaseMode))) {
              // format text for button
              DateFormat formatter = DateFormat("dd. MMM", "de_DE");
              String date = formatter.format(electionInfo.electionStart) +
                  " - " +
                  formatter.format(electionInfo.electionEnd);
              // get year for heading
              String heading = "Hochschulwahlen " +
                  DateFormat("yyyy").format(electionInfo.electionStart);

              // scaling
              double maxHeight = MediaQuery.of(context).size.height / 8;
              double maxWidth = MediaQuery.of(context).size.width * 0.9;
              double marginLeftRight = MediaQuery.of(context).size.width * 0.05;
              double containerHeight = 35;

              return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    Container(
                      height: containerHeight * 2,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            offset: Offset(0.0, 5.0),
                            blurRadius: 5.0,
                          ),
                        ],
                      ),
                      constraints: BoxConstraints(
                          maxHeight: maxHeight, maxWidth: maxWidth),
                      margin: EdgeInsets.only(
                          left: marginLeftRight, right: marginLeftRight),
                      child: Semantics(
                        child: MaterialButton(
                          padding: const EdgeInsets.all(0),
                          minWidth: double.infinity,
                          color: Theme.of(context).colorScheme.secondary,
                          onPressed: () => Navigator.of(context)
                              .pushNamed(ElectionOverviewScreen.routeName),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  color: Theme.of(context).primaryColor,
                                ),
                                height: containerHeight,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    ImageIcon(
                                      const AssetImage(
                                          "assets/icons/election/dropping-vote-in-box.png"),
                                      size: 30,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                    ),
                                    Text(heading,
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondary,
                                            fontSize: 18)),
                                    Icon(Icons.arrow_forward_ios,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .secondary,
                                        size: 24)
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: containerHeight,
                                child: Center(
                                  child: Text(
                                    date,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 16, color: Colors.black),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ]);
            } else {
              return Container();
            }
          } else {
            // is also called when ElectionInfo == null
            // this happens e. g. when API responds with code 404
            return Container();
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    // FutureBuilder is used because there has to be checked asynchronously whether
    // there is already configuration stored on the device (with shared_preferences)
    return FutureBuilder(
      future:
          Provider.of<Config>(context, listen: false).checkForStoredConfig(),
      builder: (ctx, configResultSnapshot) {
        if (configResultSnapshot.connectionState == ConnectionState.done) {
          return !configResultSnapshot.data
              ? const FirstConfigScreen()
              : Scaffold(
                  appBar: AppBar(
                    centerTitle: true,
                    title: const Text("OTH APP"),
                    actions: <Widget>[
                      IconButton(
                        icon: const Icon(Icons.settings),
                        tooltip: "Einstellungen",
                        onPressed: () {
                          Navigator.of(context)
                              .pushNamed(SettingsScreen.routeName);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.info_outline),
                        tooltip: "Informationen",
                        onPressed: () {
                          Navigator.of(context).pushNamed(InfoScreen.routeName);
                        },
                      ),
                    ],
                  ),
                  body: RearrangeableFeaturePageview(
                      electionButton: _buildElectionButton()));
        } else {
          return const Scaffold();
        }
      },
    );
  }
}
