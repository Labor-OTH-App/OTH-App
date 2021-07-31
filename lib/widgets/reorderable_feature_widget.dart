import 'dart:collection';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_bloc_dart.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_event.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_state.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/screens/bus_connection/bus_connection_overview_screen.dart';
import 'package:oth_app/screens/calendar/calendar_overview_screen.dart';
import 'package:oth_app/screens/canteen/canteen_screen.dart';
import 'package:oth_app/screens/info/useful_links_screen.dart';
import 'package:oth_app/screens/job_market/job_market_screen.dart';
import 'package:oth_app/screens/news_feed/rss_feed_screen.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_overview_screen.dart';
import 'package:oth_app/screens/timetable/timetable_screen.dart';
import 'package:page_indicator/page_indicator.dart';
import 'package:provider/provider.dart';

class ReorderableFeatureWidget extends StatefulWidget {

  final Widget _electionButton;

  ReorderableFeatureWidget(this._electionButton);

  @override
  _ReorderableFeatureWidgetState createState() => _ReorderableFeatureWidgetState();
}

enum Feature {busplans, calendar, canteen, job_market, news_feed, roomfinder, timetable, useful_links}

class _ReorderableFeatureWidgetState extends State<ReorderableFeatureWidget> {
  List<Widget> navButtonList;
  List<Feature> featureOrder;
  HashMap<Feature, Widget> featureButtonMap = new HashMap<Feature, Widget>();
  PageController controller = PageController(initialPage: 0);

  // The number of feature rows / rows containing feature buttons per page (excluding the election button)
  static const FEATURE_ROWS_PER_PAGE = 3;
  // The maximum number of features per row
  static const FEATURES_PER_ROW = 2;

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

  void _reorderFeatureList(Feature draggedFeature, Feature dragTargetFeature) {
    int oldIndex = featureOrder.indexOf(draggedFeature);
    int newIndex = featureOrder.indexOf(dragTargetFeature);
    featureOrder.replaceRange(oldIndex, oldIndex+1, [dragTargetFeature]);
    featureOrder.replaceRange(newIndex, newIndex+1, [draggedFeature]);
    setState(() {
      BlocProvider.of<FeatureButtonOrderBloc>(context)
          .add(UpdateFeatureButtonOrder(_buildFeatureStringsFromFeatures(featureOrder)));
    });
  }

  /**
   * Converts the given list of feature strings to a list of Features
   */
  List<Feature> _buildFeatureListFromStrings(List<String> featureStrings) {
    Map<String, Feature> stringToFeature = Map.fromIterable(Feature.values, key: (f) => f.toString(), value: (f) => f);
    List<Feature> orderedFeatures = [];
    for (String featureString in featureStrings) {
      orderedFeatures.add(stringToFeature[featureString]);
    }
    return orderedFeatures;
  }

  /**
   * Converts the given list of Features to a list of feature strings
   */
  List<String> _buildFeatureStringsFromFeatures(List<Feature> features) {
    Map<Feature, String> stringToFeature = Map.fromIterable(Feature.values, key: (f) => f, value: (f) => f.toString());
    List<String> orderedFeatureStrings = [];
    for (Feature feature in features) {
      orderedFeatureStrings.add(stringToFeature[feature]);
    }
    return orderedFeatureStrings;
  }

  Widget _buildNavButton(String iconPath, String text, Function onPressed,
      Feature feature, [String tooltip]) {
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

    double maxScreenWidth = MediaQuery.of(context).size.width;

    IconButton iconButton = IconButton(
        iconSize: homeScreenButtonIconSize,
        color: Theme.of(context).primaryColor,
        tooltip: tooltip,
        icon: ImageIcon(AssetImage(iconPath)),
        onPressed: onPressed
    );

    Container featureButtonContainer = Container(
      constraints: BoxConstraints(minWidth: 100, maxWidth: 200),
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
              child: iconButton,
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

    Widget featureButton =  Expanded(
        child: DragTarget(
        builder: (context, accepted, rejected) {
          return Draggable(
            onDragUpdate: (details) {
              // TODO: class parameter for specifying the offset percentage
              double xPos = details.localPosition.dx;
              double maxScreenWidthOffset;
              if (xPos != 0) {
                maxScreenWidthOffset = xPos / maxScreenWidth;
              } else {
                maxScreenWidthOffset = 0.0;
              }
              if (controller.page <= _getTotalPageAmount() - 1 && maxScreenWidthOffset >= 0.99) {
                controller.animateToPage(
                    controller.page.toInt() +1,
                    curve: Curves.easeIn,
                    duration: Duration(milliseconds: 500));
              } else if (controller.page > 0 && maxScreenWidthOffset <= 0.1) {
                controller.animateToPage(
                    controller.page.toInt() -1,
                    curve: Curves.easeIn,
                    duration: Duration(milliseconds: 500));
              }
            },
            data: feature,
            child: featureButtonContainer,
            feedback: Material(
                child: Container(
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
                    borderRadius: BorderRadius.circular(homeScreenButtonSize)
            ),
            childWhenDragging: Material(
                child: Container(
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
                    tooltip: tooltip,
                    icon: Icon(null),
                    onPressed: onPressed,
                  ),
                ),
              borderRadius: BorderRadius.all(Radius.circular(10)),

            )
          );
        },
        onWillAccept: (data) {
          return true;
        },
        onAccept: (data) {
          _reorderFeatureList(data, feature);
        }
    ));
    return featureButton;
  }

  List<Widget> _getNavButtonList() {
    featureButtonMap = _buildNavButtons();
    List<Widget> navButtonList = [];
    for (Feature feature in featureOrder) {
      navButtonList.add(featureButtonMap[feature]);
    }
    return navButtonList;
  }

  HashMap<Feature, Widget> _buildNavButtons() {
    HashMap<Feature, Widget> featureButtonMap = new HashMap<Feature, Widget>();
    featureButtonMap.putIfAbsent(Feature.news_feed, () =>
      _buildNavButton(
        "assets/icons/nav_menu/news.png",
        "NEUIGKEITEN",
            () => Navigator.pushNamed(
            context, RssFeedScreen.routeName),
        Feature.news_feed,
      ));
    featureButtonMap.putIfAbsent(Feature.timetable, () =>
      _buildNavButton(
        "assets/icons/nav_menu/graduate_cap.png",
        "STUNDENPLAN",
            () => Navigator.pushNamed(
            context, TimetableScreen.routeName),
        Feature.timetable,
      ));
    featureButtonMap.putIfAbsent(Feature.calendar, () =>
      _buildNavButton(
        "assets/icons/nav_menu/calendar.png",
        "KALENDER",
            () => Navigator.pushNamed(context,
            CalendarOverviewScreen.routeName),
        Feature.calendar,
      ));
    featureButtonMap.putIfAbsent(Feature.roomfinder, () =>
      _buildNavButton(
        "assets/icons/nav_menu/office_desk.png",
        "LERNRAUMSUCHE",
            () => Navigator.pushNamed(context,
            RoomFinderOverviewScreen.routeName),
        Feature.roomfinder,
      ));
    featureButtonMap.putIfAbsent(Feature.canteen, () =>
      _buildNavButton(
        "assets/icons/nav_menu/mensa.png",
        "MENSAPLAN",
            () => Navigator.pushNamed(context,
            CanteenOverviewScreen.routeName),
        Feature.canteen,
      ));
    featureButtonMap.putIfAbsent(Feature.job_market, () =>
      _buildNavButton(
        "assets/icons/nav_menu/work_briefcase.png",
        "JOBBÖRSE",
            () => Navigator.pushNamed(
            context, JobMarketScreen.routeName),
        Feature.job_market,
      ));
    featureButtonMap.putIfAbsent(Feature.busplans, () =>
      _buildNavButton(
        "assets/icons/nav_menu/bus.png",
        "FAHRPLÄNE",
            () => Navigator.pushNamed(
            context,
            BusConnectionOverviewScreen
                .routeName),
        Feature.busplans
      ));
    featureButtonMap.putIfAbsent(Feature.useful_links, () =>
      _buildNavButton(
        "assets/icons/nav_menu/link.png",
        "NÜTZLICHE LINKS",
            () => Navigator.pushNamed(context,
            UsefulLinksScreen.routeName),
        Feature.useful_links
      ));
    return featureButtonMap;
  }

  @override
  void initState() {
    super.initState();
  }

  List<Widget> _buildFeatureRows() {
    List<Widget> rows = [];
    for (var i = 0; i < navButtonList.length; i = i + 2) {
      Widget leftFeature = navButtonList.elementAt(i);
      Widget rightFeature;
      // Check if there is a right element for this row
      if (i+1 <= (navButtonList.length - 1)) {
        rightFeature = navButtonList.elementAt(i+1);
      }
      rows.add(Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          leftFeature,
          rightFeature,
        ]));
    }
    return rows;
  }

  int _getTotalPageAmount() {
    return (navButtonList.length / (FEATURE_ROWS_PER_PAGE*FEATURES_PER_ROW)).ceil();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder(
        bloc: BlocProvider.of<FeatureButtonOrderBloc>(context),
        builder: (BuildContext context, FeatureButtonOrderState state) {
          if (state is FeatureButtonOrderLoaded) {
            List<String> featureStrings = state.featureStrings == null ? _buildFeatureStringsFromFeatures(Feature.values) : state.featureStrings;
            featureOrder = _buildFeatureListFromStrings(featureStrings);
          }
          return _getContent();
        });
  }

  Widget _getContent() {

    this.navButtonList = _getNavButtonList();

    int totalPageAmount = _getTotalPageAmount();
    List<Widget> featureRows = _buildFeatureRows();
    List<Widget> columns = [];
    for (int i = 0; i < totalPageAmount; i++) {
      List<Widget> rowsToAdd = [];
      if (widget._electionButton != null) {
        rowsToAdd = [Row(
          mainAxisAlignment:
          MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            widget._electionButton,
            Padding(
                padding: EdgeInsets.only(top: 10)),
          ],
        )];
      }
      int indexOfLastRowOfPage;
      int featuresPerPage = FEATURE_ROWS_PER_PAGE * FEATURES_PER_ROW;
      int remaingFeatureAmount = navButtonList.length - i * featuresPerPage;
      int rowsNeededForRemainingFeatures = (remaingFeatureAmount/FEATURES_PER_ROW).ceil();
      // Do all remaining rows fit on the current page?
      if (rowsNeededForRemainingFeatures <= FEATURE_ROWS_PER_PAGE) {
        // If so, the index of the last feature of the page is the index for the last feature in the list
        int indexOfLastFeatureOfPage = navButtonList.length -1;
        indexOfLastRowOfPage = (indexOfLastFeatureOfPage/FEATURES_PER_ROW).floor();
      } else {
        // Otherwise, the index of the last feature of the page depends on the current page number
        // and amount of features per page
        indexOfLastRowOfPage = ((i+1)*FEATURE_ROWS_PER_PAGE) -1;
      }
      rowsToAdd.addAll(featureRows.getRange(i * FEATURE_ROWS_PER_PAGE, indexOfLastRowOfPage+1));
      columns.add(Column(
        children: <Widget>[
          Padding(padding: EdgeInsets.only(top: 10)),
          Flexible(
            fit: FlexFit.tight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: rowsToAdd,
            ),
          ),
        ],
      ));
    }

    return PageIndicatorContainer(
      child: PageView(
        allowImplicitScrolling: true,
        scrollDirection: Axis.horizontal,
        physics: const CustomPageViewScrollPhysics(),
        controller: controller,
        children: columns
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
    );
  }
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