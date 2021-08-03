import 'dart:async';
import 'dart:convert';

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/election/election_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_bloc_dart.dart';
import 'package:oth_app/blocs/lecture/lecture_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/university_room/room_bloc.dart';
import 'package:oth_app/helpers/data_helper.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/models/timetable/timetable_occurrence_screen_arguments.dart';
import 'package:oth_app/repositories/election_repository.dart';
import 'package:oth_app/screens/calendar/calendar_overview_screen.dart';
import 'package:oth_app/screens/bus_connection/bus_connection_overview_screen.dart';
import 'package:oth_app/screens/calendar/event_detail_screen.dart';
import 'package:oth_app/screens/election/election_informations_screen.dart';
import 'package:oth_app/screens/election/election_overview_screen.dart';
import 'package:oth_app/screens/election/candidate_detail_screen.dart';
import 'package:oth_app/screens/election/candidate_favorites_screen.dart';
import 'package:oth_app/screens/election/candidate_overview_screen.dart';
import 'package:oth_app/screens/election/show_election_pdf_screen.dart';
import 'package:oth_app/screens/info/info_screen.dart';
import 'package:oth_app/screens/info/useful_links_screen.dart';
import 'package:oth_app/screens/job_market/job_item_detail_screen.dart';
import 'package:oth_app/screens/show_pdf_from_data_screen.dart';
import 'package:oth_app/screens/canteen/canteen_screen.dart';
import 'package:oth_app/screens/first_config/first_config_screen.dart';
import 'package:oth_app/screens/timetable/add_subject_screen.dart';
import 'package:oth_app/screens/timetable/subjects_overview_screen.dart';
import 'package:oth_app/screens/timetable/timetable_occurrence_screen.dart';
import 'package:oth_app/screens/timetable/timetable_screen.dart';
import 'package:oth_app/widgets/reorderable_feature_widget.dart';
import 'package:rxdart/rxdart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_detail_rooms_screen.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_overview_screen.dart';
import 'package:oth_app/screens/show_pdf_from_url_screen.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/screens/job_market/job_market_screen.dart';
import 'package:oth_app/screens/info/dsgvo_statement_screen.dart';
import 'package:oth_app/screens/info/feedback_screen.dart';
import 'package:oth_app/screens/news_feed/feed_item_webview_screen.dart';
import 'package:oth_app/screens/news_feed/rss_feed_screen.dart';
import 'package:oth_app/screens/info/copyright_screen.dart';
import 'package:oth_app/screens/info/acknowledgements_screen.dart';
import 'package:oth_app/screens/settings/notifications_screen.dart';
import 'package:oth_app/screens/settings/settings_screen.dart';
import 'package:page_indicator/page_indicator.dart';

import 'blocs/bus_connection/bus_connection_bloc.dart';
import 'helpers/notifications_helper.dart';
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
  var initializationSettingsAndroid = AndroidInitializationSettings('app_icon');

  // iOS initialization settings of local notifications
  var initializationSettingsIOS = IOSInitializationSettings(
      onDidReceiveLocalNotification:
          (int id, String title, String body, String payload) async {
    didReceiveLocalNotificationSubject.add(ReceivedNotification(
        id: id, title: title, body: body, payload: payload));
  });

  // initialize the settings
  var initializationSettings = InitializationSettings(
      initializationSettingsAndroid, initializationSettingsIOS);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings,
      onSelectNotification: (String payload) async {
    selectNotificationSubject.add(payload);
  });

  // restrict the app orientation to portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) => runApp(OthApp()));
}

enum Feature {calendar, canteen, job_market, lecture, news_feed, roomfinder, timetable, university_room}

class OthApp extends StatelessWidget {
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
        BlocProvider<FeatureButtonOrderBloc>(create: (context) => FeatureButtonOrderBloc())
      ],
      child: Shortcuts(
        shortcuts: <LogicalKeySet, Intent>{
          LogicalKeySet(LogicalKeyboardKey.select): const ActivateIntent(),
        },
        child: MaterialApp(
          title: "OTH APP",
          showSemanticsDebugger: false,
          theme: ThemeData(
            primaryColor: Colors.black,
            accentColor: Color(0xffF2F2F2),
            canvasColor: Color(0xffE0E0E0),
            focusColor: Color(0xffA1CD08),
            fontFamily: 'ABeeZee',
          ),
          home: HomeScreen(),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: [
            const Locale('de', 'DE'),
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
            HomeScreen.routeName: (ctx) => HomeScreen(),
            CalendarOverviewScreen.routeName: (ctx) => CalendarOverviewScreen(),
            BusConnectionOverviewScreen.routeName: (ctx) =>
                BusConnectionOverviewScreen(),
            CanteenOverviewScreen.routeName: (ctx) => CanteenOverviewScreen(),
            FirstConfigScreen.routeName: (ctx) => FirstConfigScreen(),
            CopyrightScreen.routeName: (ctx) => CopyrightScreen(),
            DsgvoStatementScreen.routeName: (ctx) => DsgvoStatementScreen(),
            AcknowledgementsScreen.routeName: (ctx) => AcknowledgementsScreen(),
            NotificationsScreen.routeName: (ctx) => NotificationsScreen(),
            FeedbackScreen.routeName: (ctx) => FeedbackScreen(),
            SettingsScreen.routeName: (ctx) => SettingsScreen(),
            RssFeedScreen.routeName: (ctx) => RssFeedScreen(),
            FeedItemWebviewScreen.routeName: (ctx) => FeedItemWebviewScreen(),
            RoomFinderOverviewScreen.routeName: (ctx) =>
                RoomFinderOverviewScreen(),
            RoomFinderDetailRoomsScreen.routeName: (ctx) =>
                RoomFinderDetailRoomsScreen(),
            JobMarketScreen.routeName: (ctx) => JobMarketScreen(),
            JobMarketFavoritesScreen.routeName: (ctx) =>
                JobMarketFavoritesScreen(),
            JobItemDetailScreen.routeName: (ctx) => JobItemDetailScreen(),
            ShowPdfFromUrlScreen.routeName: (ctx) => ShowPdfFromUrlScreen(),
            ShowPdfFromDataScreen.routeName: (ctx) => ShowPdfFromDataScreen(),
            TimetableScreen.routeName: (ctx) => TimetableScreen(),
            SubjectsOverviewScreen.routeName: (ctx) => SubjectsOverviewScreen(),
            AddSubjectScreen.routeName: (ctx) => AddSubjectScreen(),
            TimetableOccurrenceScreen.routeName: (ctx) =>
                TimetableOccurrenceScreen(),
            InfoScreen.routeName: (ctx) => InfoScreen(),
            UsefulLinksScreen.routeName: (ctx) => UsefulLinksScreen(),
            ElectionOverviewScreen.routeName: (ctx) => ElectionOverviewScreen(),
            ElectionInformationScreen.routeName: (ctx) =>
                ElectionInformationScreen(),
            ShowElectionPdfScreen.routeName: (ctx) => ShowElectionPdfScreen(),
            CandidateOverviewScreen.routeName: (ctx) =>
                CandidateOverviewScreen(),
            CandidateFavoritesScreen.routeName: (ctx) =>
                CandidateFavoritesScreen(),
            CandidateDetailScreen.routeName: (ctx) => CandidateDetailScreen()
          },
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  static const routeName = "/home-screen";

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
              child: Text('Ok'),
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
        print("Received Event Payload.");
        Navigator.pushNamed(context, CalendarOverviewScreen.routeName);
        Navigator.pushNamed(context, EventDetailScreen.routeName,
            arguments: Event.fromJson(jsonPayload["event"]));
      } else if (jsonPayload.containsKey("timetableOccurrence") &&
          jsonPayload.containsKey("subject")) {
        print("Received TimetableOccurrence Payload.");
        Navigator.pushNamed(context, TimetableScreen.routeName);
        Navigator.pushNamed(context, TimetableOccurrenceScreen.routeName,
            arguments:
                TimetableOccurrenceScreenArguments.fromJson(jsonPayload));
      } else if (jsonPayload.containsKey("elections")) {
        print("Received Election Payload.");
        Navigator.pushNamed(context, ElectionOverviewScreen.routeName);
      } else {
        print("Unknown payload received:" + payload);
      }
    } else {
      print("No notification payload received.");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _selectListener.cancel();
    _didReceiveListener.cancel();
    super.dispose();
  }

  Widget _buildNotificationBadge(String name) {
    bool visible;
    if (name == 'NEUIGKEITEN' &&
        Provider.of<Config>(context, listen: true).isNotificationNews()) {
      visible = true;
    } else if (name == 'JOBBÖRSE' &&
        Provider.of<Config>(context, listen: true).isNotificationJobs()) {
      visible = true;
    } else {
      visible = false;
    }

    if (name == 'JOBBÖRSE') {
      return BlocBuilder<JobMarketBloc, JobMarketState>(
          bloc: BlocProvider.of<JobMarketBloc>(context),
          builder: (BuildContext context, JobMarketState state) {
            var notificationCount = 0;
            if (state is JobMarketLoaded) {
              notificationCount = state.newItemCount;
            }
            return _buildNotificationIcon(notificationCount, visible, name);
          });
    } else if (name == 'NEUIGKEITEN') {
      return BlocBuilder<NewsFeedBloc, NewsFeedState>(
          bloc: BlocProvider.of<NewsFeedBloc>(context),
          builder: (BuildContext context, NewsFeedState state) {
            var notificationCount = 0;
            if (state is NewsFeedLoaded) {
              notificationCount = state.newItemCount;
            }
            return _buildNotificationIcon(notificationCount, visible, name);
          });
    } else {
      return Visibility(visible: false, child: Container());
    }
  }

  Widget _buildNotificationIcon(
      int notificationCount, bool visible, String name) {
    return Visibility(
        visible: notificationCount > 0 && visible,
        child: Positioned(
          right: 0,
          child: Container(
            padding: EdgeInsets.all(3),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                //borderRadius: BorderRadius.circular(10),
                color: Colors.deepOrange),
            constraints: BoxConstraints(
              minWidth: 20,
              minHeight: 20,
            ),
            child: Align(
                alignment: Alignment.center,
                child: Text(
                  '$notificationCount',
                  semanticsLabel: "Benachrichtigungsanzahl für " +
                      name +
                      ": " +
                      '$notificationCount',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                  ),
                  // textAlign: TextAlign.center,
                )),
          ),
        ));
  }

  Widget _buildNavButton(String iconPath, String text, Function onPressed,
      [Feature feature, String tooltip]) {
    double homeScreenButtonSize = ((MediaQuery.of(context).size.height -
            MediaQuery.of(context).padding.top) /
        7);

    double homeScreenButtonMargin = (0.088 *
            (MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top)) -
        40.023;

    double homeScreenButtonIconSize = homeScreenButtonSize * 0.65;

    if (tooltip == null) {
      tooltip = text;
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: homeScreenButtonMargin),
      child: Column(
        children: <Widget>[
          Stack(children: <Widget>[
            Container(
              margin: EdgeInsets.only(bottom: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).accentColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    offset: new Offset(0.0, 5.0),
                    blurRadius: 5.0,
                  ),
                ],
              ),
              height: homeScreenButtonSize,
              width: homeScreenButtonSize,
              child: IconButton(
                iconSize: homeScreenButtonIconSize,
                color: Theme.of(context).primaryColor,
                tooltip: tooltip,
                icon: ImageIcon(AssetImage(iconPath)),
                onPressed: onPressed,
              ),
            ),
            _buildNotificationBadge(text)
          ]),
          // Aligns the buttons with each other because the text had different lengths
          Container(
            constraints: BoxConstraints(
              minWidth: (MediaQuery.of(context).size.width / 2) -
                  (MediaQuery.of(context).size.width / 12),
            ),
          ),
          Semantics(
            excludeSemantics: true,
            child: Card(
              elevation: 4,
              color: Theme.of(context).accentColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25)),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black87),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void scheduleNotifications(DateTime start, DateTime end, DateTime now) {
    try {
      int startTimeInHours = 8;
      DateTime notificationTime =
          DateTime(start.year, start.month, start.day, startTimeInHours);
      while (notificationTime.isBefore(end)) {
        if (now.isBefore(notificationTime)) {
          flutterLocalNotificationsPlugin.schedule(
              notificationTime.hashCode,
              "Hochschuhlwahlen 2021!",
              "Ab jetzt kannst du wählen!",
              notificationTime,
              platformChannelSpecifics,
              androidAllowWhileIdle: true,
              payload: json.encode({"elections": null}));
        }
        notificationTime = notificationTime.add(Duration(days: 1));
      }
    } catch (error) {
      print("An error occurred while scheduling election notifications:" +
          error.toString());
    }
  }

  Widget _buildElectionButton() {
    ElectionRepository electionRepository = ElectionRepository.instance;
    return FutureBuilder(
        future: electionRepository.fetchElectionInfo(),
        builder: (context, AsyncSnapshot<ElectionInfo> snapshot) {
          if (snapshot.hasData) {
            // show the election button only when we are in the election time box
            ElectionInfo electionInfo = snapshot.data;
            DateTime now = DateTime.now();

            scheduleNotifications(
                electionInfo.electionStart, electionInfo.electionEnd, now);

            if (electionInfo.startShowElectionInfo.isBefore(now) &&
                electionInfo.endShowElectionInfo.isAfter(now)) {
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
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            offset: new Offset(0.0, 5.0),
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
                          padding: EdgeInsets.all(0),
                          minWidth: double.infinity,
                          color: Theme.of(context).accentColor,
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
                                      AssetImage(
                                          "assets/icons/election/dropping-vote-in-box.png"),
                                      size: 30,
                                      color: Theme.of(context).accentColor,
                                    ),
                                    Text(heading,
                                        style: TextStyle(
                                            color:
                                                Theme.of(context).accentColor,
                                            fontSize: 18)),
                                    Icon(Icons.arrow_forward_ios,
                                        color: Theme.of(context).accentColor,
                                        size: 24)
                                  ],
                                ),
                              ),
                              Container(
                                height: containerHeight,
                                child: Center(
                                  child: Text(
                                    date,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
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
        if (configResultSnapshot.connectionState == ConnectionState.done)
          return !configResultSnapshot.data
              ? FirstConfigScreen()
              : Scaffold(
            appBar: AppBar(
              centerTitle: true,
              title: Text("OTH APP"),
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
            body: RearrangeableFeaturePageview(_buildElectionButton())
          );
        else
          return Scaffold();
      },
    );
  }

  //@override
  Widget buildold(BuildContext context) {
    // FutureBuilder is used because there has to be checked asynchronously whether
    // there is already configuration stored on the device (with shared_preferences)
    return FutureBuilder(
      future:
          Provider.of<Config>(context, listen: false).checkForStoredConfig(),
      builder: (ctx, configResultSnapshot) {
        if (configResultSnapshot.connectionState == ConnectionState.done)
          return !configResultSnapshot.data
              ? FirstConfigScreen()
              : Scaffold(
                  appBar: AppBar(
                    centerTitle: true,
                    title: Text("OTH APP"),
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
                  body: PageIndicatorContainer(
                    child: PageView(
                      allowImplicitScrolling: true,
                      scrollDirection: Axis.horizontal,
                      physics: const CustomPageViewScrollPhysics(),
                      controller: controller,
                      children: <Widget>[
                        Column(
                          children: <Widget>[
                            Padding(padding: EdgeInsets.only(top: 10)),
                            Flexible(
                              fit: FlexFit.tight,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: <Widget>[
                                      _buildElectionButton(),
                                      Padding(
                                          padding: EdgeInsets.only(top: 10)),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: <Widget>[
                                      _buildNavButton(
                                        "assets/icons/nav_menu/news.png",
                                        "NEUIGKEITEN",
                                        () => Navigator.pushNamed(
                                            context, RssFeedScreen.routeName),
                                        Feature.news_feed,
                                      ),
                                      _buildNavButton(
                                        "assets/icons/nav_menu/graduate_cap.png",
                                        "STUNDENPLAN",
                                        () => Navigator.pushNamed(
                                            context, TimetableScreen.routeName),
                                        Feature.timetable,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: <Widget>[
                                      _buildNavButton(
                                        "assets/icons/nav_menu/calendar.png",
                                        "KALENDER",
                                        () => Navigator.pushNamed(context,
                                            CalendarOverviewScreen.routeName),
                                        Feature.calendar,
                                      ),
                                      _buildNavButton(
                                        "assets/icons/nav_menu/office_desk.png",
                                        "LERNRAUMSUCHE",
                                        () => Navigator.pushNamed(context,
                                            RoomFinderOverviewScreen.routeName),
                                        Feature.roomfinder,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: <Widget>[
                                      _buildNavButton(
                                        "assets/icons/nav_menu/mensa.png",
                                        "MENSAPLAN",
                                        () => Navigator.pushNamed(context,
                                            CanteenOverviewScreen.routeName),
                                        Feature.canteen,
                                      ),
                                      _buildNavButton(
                                        "assets/icons/nav_menu/work_briefcase.png",
                                        "JOBBÖRSE",
                                        () => Navigator.pushNamed(
                                            context, JobMarketScreen.routeName),
                                        Feature.job_market,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Column(
                          children: <Widget>[
                            Padding(padding: EdgeInsets.only(top: 10)),
                            Flexible(
                              flex: 1,
                              fit: FlexFit.tight,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: <Widget>[_buildElectionButton()],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: <Widget>[
                                      _buildNavButton(
                                        "assets/icons/nav_menu/bus.png",
                                        "FAHRPLÄNE",
                                        () => Navigator.pushNamed(
                                            context,
                                            BusConnectionOverviewScreen
                                                .routeName),
                                      ),
                                      _buildNavButton(
                                        "assets/icons/nav_menu/link.png",
                                        "NÜTZLICHE LINKS",
                                        () => Navigator.pushNamed(context,
                                            UsefulLinksScreen.routeName),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    align: IndicatorAlign.bottom,
                    length: 2,
                    indicatorSpace: 10.0,
                    padding: EdgeInsets.fromLTRB(
                        10,
                        10,
                        10,
                        (((MediaQuery.of(context).size.height -
                                    MediaQuery.of(context).padding.top) /
                                50) *
                            1.1)),
                    indicatorColor: Colors.grey,
                    indicatorSelectorColor: Colors.black,
                    shape: IndicatorShape.circle(size: 12),
                  ),
                );
        else
          return Scaffold();
      },
    );
  }
}
