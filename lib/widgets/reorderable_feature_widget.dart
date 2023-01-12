import 'dart:collection';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_bloc_dart.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_event.dart';
import 'package:oth_app/blocs/feature_button_order/feature_button_order_state.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/webview_screen_arguments.dart';
import 'package:oth_app/screens/bus_connection/bus_connection_overview_screen.dart';
import 'package:oth_app/screens/calendar/calendar_overview_screen.dart';
import 'package:oth_app/screens/canteen/canteen_screen.dart';
import 'package:oth_app/screens/info/useful_links_screen.dart';
import 'package:oth_app/screens/job_market/job_market_screen.dart';
import 'package:oth_app/screens/news_feed/rss_feed_screen.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_overview_screen.dart';
import 'package:oth_app/screens/timetable/timetable_screen.dart';
import 'package:oth_app/screens/webview_screen.dart';
import 'package:page_indicator/page_indicator.dart';

class RearrangeableFeaturePageview extends StatefulWidget {
  final Widget electionButton;

  const RearrangeableFeaturePageview({Key key, this.electionButton})
      : super(key: key);

  @override
  _RearrangeableFeaturePageviewState createState() =>
      _RearrangeableFeaturePageviewState();
}

enum Feature {
  busplans,
  calendar,
  canteen,
  // ignore: constant_identifier_names
  job_market,
  // ignore: constant_identifier_names
  news_feed,
  roomfinder,
  timetable,
  // ignore: constant_identifier_names
  useful_links,
  // ignore: constant_identifier_names
  ur_walking
}

class _RearrangeableFeaturePageviewState
    extends State<RearrangeableFeaturePageview> with TickerProviderStateMixin {
  AppLocalizations _loc;

  List<Widget> navButtonList;
  List<Feature> featureOrder;
  HashMap<Feature, Widget> featureButtonMap = HashMap<Feature, Widget>();
  PageController controller = PageController(initialPage: 0);

  static const featureRowsPerPage = 3;

  static const featuresPerRow = 2;

  // The threshold percentage value at which a right screen switch will be initialized if a feature button is dragged to the edge of the screen
  static const rightScreenSwitchRationThreshold = 0.05;

  // The threshold percentage value at which a left screen switch will be initialized if a feature button is dragged to the edge of the screen
  static const leftScreenSwitchRatioThreshold = 0.05;

  // false; direct swap without animation; true: swap of every element in between with animation
  static const swapAnimation = false;

  final HashMap<Feature, AnimationController> _shakeAnimationControllersMap =
      HashMap();

  // boolean used for stoping shake animation
  bool _allShaking = false;

  // in ms
  static const shakeAnimationOffset = 10;

  // [0]: x-axis [1]: y-axis and x-axis
  final HashMap<Feature, List<AnimationController>>
      _swapAnimationControllersMap = HashMap();

  // [0]: x-axis direction [1]: y-axis direction (both can either be -1 or 1)
  final HashMap<Feature, List<int>> _animationDirectionsMap = HashMap();

  // opacity 1: visible, 0: invisible
  // not using Visible widget to not screw with the order of widgets
  final HashMap<Feature, double> _opacityMap = HashMap();

  bool _isUpdatingBeforeAnimation = false;

  Widget _buildNotificationIcon(
          int notificationCount, bool visible, String name) =>
      Visibility(
          visible: notificationCount > 0 && visible,
          child: Positioned(
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  //borderRadius: BorderRadius.circular(10),
                  color: Colors.deepOrange),
              constraints: const BoxConstraints(
                minWidth: 20,
                minHeight: 20,
              ),
              child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    '$notificationCount',
                    semanticsLabel:
                        '${_loc.reorderable_feature_notification_count} '
                        '$name: $notificationCount',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                    // textAlign: TextAlign.center,
                  )),
            ),
          ));

  Widget _buildNotificationBadge(String name) {
    if (name == 'JOBBÖRSE') {
      return BlocBuilder<JobMarketBloc, JobMarketState>(
          bloc: BlocProvider.of<JobMarketBloc>(context),
          builder: (BuildContext context, JobMarketState state) {
            var notificationCount = 0;
            if (state is JobMarketLoaded) {
              notificationCount = state.newItemCount;
            }
            return _buildNotificationIcon(notificationCount, true, name);
          });
    } else if (name == 'NEUIGKEITEN') {
      return BlocBuilder<NewsFeedBloc, NewsFeedState>(
          bloc: BlocProvider.of<NewsFeedBloc>(context),
          builder: (BuildContext context, NewsFeedState state) {
            var notificationCount = 0;
            if (state is NewsFeedLoaded) {
              notificationCount = state.newItemCount;
            }
            return _buildNotificationIcon(notificationCount, true, name);
          });
    } else {
      return Visibility(visible: false, child: Container());
    }
  }

  // may swap the positions of the given features and persist the change
  // swapping works like homescreen of ios or android; every affected items postion increases or decreases
  // if no animation is wanted, the widgets are swapped instantaniously
  // todo?: use https://pub.dev/packages/reorderables to make animation look more smooth (currently no support for 2 pages)
  Future<void> _reorderFeatureList(Feature draggedFeature,
      Feature dragTargetFeature, bool swapAnimation) async {
    setState(() {
      // make dragged feature invisible so it is not seen on previous position before animations are run
      _opacityMap[draggedFeature] = 0.0;
      // set to true to not update feature list again
      _isUpdatingBeforeAnimation = true;
    });

    // wait very short time to make animation look smoother at the beginning
    await Future.delayed(const Duration(milliseconds: 10));

    final int oldIndex = featureOrder.indexOf(draggedFeature);
    final int newIndex = featureOrder.indexOf(dragTargetFeature);

    // swap every item between these indices
    // lower position of features by 1
    if (swapAnimation) {
      if (newIndex >= oldIndex) {
        for (int i = oldIndex; i < newIndex; i++) {
          final Feature nextFeature = featureOrder[i + 1];
          featureOrder[i] = nextFeature;
          // swap one right
          if (i % 2 == 0) {
            _animationDirectionsMap[nextFeature][0] = -1;
            await _swapAnimationControllersMap[nextFeature][0].forward();
            _swapAnimationControllersMap[nextFeature][0].reset();
            // swap top left
          } else {
            _animationDirectionsMap[nextFeature][0] = 1;
            _animationDirectionsMap[nextFeature][1] = -1;
            await _swapAnimationControllersMap[nextFeature][1].forward();
            _swapAnimationControllersMap[nextFeature][1].reset();
          }
        }
        // increase position of features by 1
      } else {
        for (int i = oldIndex; i > newIndex; i--) {
          final Feature previousFeature = featureOrder[i - 1];
          featureOrder[i] = previousFeature;
          // swap one left
          if (i % 2 == 1) {
            _animationDirectionsMap[previousFeature][0] = 1;
            await _swapAnimationControllersMap[previousFeature][0].forward();
            _swapAnimationControllersMap[previousFeature][0].reset();
            // swap bottom right
          } else {
            _animationDirectionsMap[previousFeature][0] = -1;
            _animationDirectionsMap[previousFeature][1] = 1;
            await _swapAnimationControllersMap[previousFeature][1].forward();
            _swapAnimationControllersMap[previousFeature][1].reset();
          }
        }
      }
    } else {
      // swap direct without previous iteration of widgets in between
      featureOrder[oldIndex] = dragTargetFeature;
    }

    // final swap
    featureOrder[newIndex] = draggedFeature;

    setState(() {
      // make dragged feature visible again
      _opacityMap[draggedFeature] = 1.0;
      // set to false to update feature list before building again
      _isUpdatingBeforeAnimation = false;
      BlocProvider.of<FeatureButtonOrderBloc>(context).add(
          UpdateFeatureButtonOrder(
              _buildFeatureStringsFromFeatures(featureOrder)));
    });
  }

  List<Feature> _buildFeatureListFromStrings(List<String> featureStrings) {
    final Map<String, Feature> stringToFeature = Map.fromIterable(
        Feature.values,
        key: (f) => f.toString(),
        value: (f) => f);
    final List<Feature> orderedFeatures = [];
    for (final String featureString in featureStrings) {
      orderedFeatures.add(stringToFeature[featureString]);
    }
    return orderedFeatures;
  }

  List<String> _buildFeatureStringsFromFeatures(List<Feature> features) {
    final Map<Feature, String> stringToFeature = Map.fromIterable(
        Feature.values,
        key: (f) => f,
        value: (f) => f.toString());
    final List<String> orderedFeatureStrings = [];
    for (final Feature feature in features) {
      orderedFeatureStrings.add(stringToFeature[feature]);
    }
    return orderedFeatureStrings;
  }

  Widget _getFeatureButtonContainer(
          homeScreenButtonSize, homeScreenButtonIconSize, icon, onPressed) =>
      Container(
          margin: const EdgeInsets.only(bottom: 2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.secondary,
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                offset: Offset(0, 5),
                blurRadius: 5,
              ),
            ],
          ),
          height: homeScreenButtonSize,
          width: homeScreenButtonSize,
          child: IconButton(
              iconSize: homeScreenButtonIconSize,
              color: Theme.of(context).primaryColor,
              icon: icon,
              onPressed: onPressed));

  // This function is needed for switching the screen once a feature button has been dragged to the edge
  // of the screen and a new page in that direction exists.
  Future<void> _onDragUpdate(DragUpdateDetails details) async {
    final double maxScreenWidth = MediaQuery.of(context).size.width;
    final double xPos = details.globalPosition.dx;

    double maxScreenWidthOffsetRatio;
    if (xPos != 0) {
      maxScreenWidthOffsetRatio = xPos / maxScreenWidth;
    } else {
      maxScreenWidthOffsetRatio = 0.0;
    }
    // Check if a switch to the next page is necessary or else if a switch to the previous page is necessary
    if (controller.page < _getTotalPageAmount() - 1 &&
        maxScreenWidthOffsetRatio >= 1.0 - rightScreenSwitchRationThreshold) {
      await controller.animateToPage(controller.page.toInt() + 1,
          curve: Curves.fastLinearToSlowEaseIn,
          duration: const Duration(milliseconds: 600));
    } else if (controller.page > 0 &&
        maxScreenWidthOffsetRatio <= leftScreenSwitchRatioThreshold) {
      await controller.animateToPage(controller.page.toInt() - 1,
          curve: Curves.fastLinearToSlowEaseIn,
          duration: const Duration(milliseconds: 600));
    }
  }

  Widget _buildDraggableFeatureNavButton(
      String iconPath, String text, Function onPressed, Feature feature) {
    final double homeScreenButtonSize = (MediaQuery.of(context).size.height -
            MediaQuery.of(context).padding.top) /
        7;

    final double homeScreenButtonMargin = (0.088 *
            (MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top)) -
        40.023;

    final double homeScreenButtonIconSize = homeScreenButtonSize * 0.65;

    final Container featureButton = Container(
      constraints: const BoxConstraints(minWidth: 100, maxWidth: 200),
      margin: EdgeInsets.symmetric(vertical: homeScreenButtonMargin),
      child: Column(
        children: <Widget>[
          Stack(children: <Widget>[
            _getFeatureButtonContainer(
                homeScreenButtonSize,
                homeScreenButtonIconSize,
                ImageIcon(AssetImage(iconPath)),
                onPressed),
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
              color: Theme.of(context).colorScheme.secondary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black87),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (featureOrder.indexOf(feature) == 8) {
      return _getDraggableFeatureButtonFlexible(feature, featureButton,
          homeScreenButtonSize, homeScreenButtonIconSize, iconPath, onPressed);
    } else {
      return _getDraggableFeatureButtonExpanded(feature, featureButton,
          homeScreenButtonSize, homeScreenButtonIconSize, iconPath, onPressed);
    }
  }

  // start shaking animation when drag is started
  Future<void> _onDragStarted() async {
    // start every shaking widget with a little delay
    for (final Feature feature in _shakeAnimationControllersMap.keys) {
      await _shakeAnimationControllersMap[feature].repeat();
      await Future.delayed(const Duration(milliseconds: shakeAnimationOffset));
    }
    // true when all futures are awaited -> every widget shaking
    _allShaking = true;
  }

  // stop shaking animation when drag is stopped
  Future<void> _onDragEnd(DraggableDetails details) async {
    // only reset shaking if every widget is shaking to prevent race conditions
    while (!_allShaking) {
      // wait until all widgets are set to shaking from _onDragStarted()
      await Future.delayed(const Duration(milliseconds: 50));
    }
    for (final Feature feature in _shakeAnimationControllersMap.keys) {
      _shakeAnimationControllersMap[feature].reset();
      _shakeAnimationControllersMap[feature].stop();
    }

    _allShaking = false;
  }

  AnimatedBuilder _getAnimatedBuilder(
      Feature feature,
      Container featureButton,
      double homeScreenButtonSize,
      double homeScreenButtonIconSize,
      String iconPath,
      Function onPressed) {
    // get screen values
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    return AnimatedBuilder(
        animation: _swapAnimationControllersMap[feature][1],
        child: AnimatedBuilder(
            animation: _swapAnimationControllersMap[feature][0],
            child: AnimatedBuilder(
                animation: _shakeAnimationControllersMap[feature],
                child: LongPressDraggable(
                  onDragStarted: _onDragStarted,
                  onDragUpdate: _onDragUpdate,
                  onDragEnd: _onDragEnd,
                  data: feature,
                  feedback: Material(
                      borderRadius: BorderRadius.circular(homeScreenButtonSize),
                      child: _getFeatureButtonContainer(
                          homeScreenButtonSize,
                          homeScreenButtonIconSize,
                          ImageIcon(AssetImage(iconPath)),
                          onPressed)),
                  // leaves blank part on screen when elem is dragged (like on homescreen of iOS/android)
                  childWhenDragging: Container(),
                  child: featureButton,
                ),
                builder: (BuildContext context, Widget child) {
                  // shaking animation
                  final dx = sin(
                      _shakeAnimationControllersMap[feature].value * 15 * pi);
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: child,
                  );
                }),
            builder: (BuildContext context, Widget child) {
              // move on x axis animation to the right side
              final dx = _swapAnimationControllersMap[feature][0].value *
                  screenWidth /
                  2 *
                  _animationDirectionsMap[feature][0];
              return Transform.translate(
                offset: Offset(dx, 0),
                child: child,
              );
            }),
        builder: (BuildContext context, Widget child) {
          // move on y axis and x axis animation
          final dx = _swapAnimationControllersMap[feature][1].value *
              screenWidth /
              2 *
              _animationDirectionsMap[feature][0];
          final dy = _swapAnimationControllersMap[feature][1].value *
              screenHeight /
              4.3 *
              _animationDirectionsMap[feature][1];
          return Transform.translate(
            offset: Offset(dx, dy),
            child: child,
          );
        });
  }

  Widget _getDraggableFeatureButtonExpanded(
      Feature feature,
      Container featureButton,
      double homeScreenButtonSize,
      double homeScreenButtonIconSize,
      String iconPath,
      Function onPressed) {
    final Widget draggableFeatureButton = Expanded(
        child: Opacity(
            opacity: _opacityMap[feature],
            child: DragTarget(
                builder: (context, accepted, rejected) => _getAnimatedBuilder(
                    feature,
                    featureButton,
                    homeScreenButtonSize,
                    homeScreenButtonIconSize,
                    iconPath,
                    onPressed),
                onWillAccept: (data) => true,
                onAccept: (data) async {
                  await _reorderFeatureList(data, feature, swapAnimation);
                })));
    return draggableFeatureButton;
  }

  Widget _getDraggableFeatureButtonFlexible(
      Feature feature,
      Container featureButton,
      double homeScreenButtonSize,
      double homeScreenButtonIconSize,
      String iconPath,
      Function onPressed) {
    final Widget draggableFeatureButton = Flexible(
        child: Opacity(
            opacity: _opacityMap[feature],
            child: DragTarget(
                builder: (context, accepted, rejected) => _getAnimatedBuilder(
                    feature,
                    featureButton,
                    homeScreenButtonSize,
                    homeScreenButtonIconSize,
                    iconPath,
                    onPressed),
                onWillAccept: (data) => true,
                onAccept: (data) async {
                  await _reorderFeatureList(data, feature, swapAnimation);
                })));
    return draggableFeatureButton;
  }

  List<Widget> _getNavButtonList() {
    featureButtonMap = _buildNavButtons();
    final List<Widget> navButtonList = [];
    for (final Feature feature in featureOrder) {
      navButtonList.add(featureButtonMap[feature]);
    }
    return navButtonList;
  }

  // Builds and returns a map containing a navigation button for each feature
  HashMap<Feature, Widget> _buildNavButtons() {
    final HashMap<Feature, Widget> featureButtonMap =
        HashMap<Feature, Widget>();
    featureButtonMap.putIfAbsent(
        Feature.news_feed,
        () => _buildDraggableFeatureNavButton(
              'assets/icons/nav_menu/news.png',
              _loc.reorderable_feature_nav_news.toUpperCase(),
              () async {
                await Navigator.pushNamed(context, RssFeedScreen.routeName);
              },
              Feature.news_feed,
            ));
    featureButtonMap.putIfAbsent(
        Feature.timetable,
        () => _buildDraggableFeatureNavButton(
              'assets/icons/nav_menu/graduate_cap.png',
              _loc.reorderable_feature_nav_timetable.toUpperCase(),
              () async {
                await Navigator.pushNamed(context, TimetableScreen.routeName);
              },
              Feature.timetable,
            ));
    featureButtonMap.putIfAbsent(
        Feature.calendar,
        () => _buildDraggableFeatureNavButton(
              'assets/icons/nav_menu/calendar.png',
              _loc.reorderable_feature_nav_calendar.toUpperCase(),
              () async {
                await Navigator.pushNamed(
                    context, CalendarOverviewScreen.routeName);
              },
              Feature.calendar,
            ));
    featureButtonMap.putIfAbsent(
        Feature.roomfinder,
        () => _buildDraggableFeatureNavButton(
              'assets/icons/nav_menu/office_desk.png',
              _loc.reorderable_feature_nav_search_learning_space.toUpperCase(),
              () async {
                await Navigator.pushNamed(
                    context, RoomFinderOverviewScreen.routeName);
              },
              Feature.roomfinder,
            ));
    featureButtonMap.putIfAbsent(
        Feature.canteen,
        () => _buildDraggableFeatureNavButton(
              'assets/icons/nav_menu/mensa.png',
              _loc.reorderable_feature_nav_canteen_plan.toUpperCase(),
              () async {
                await Navigator.pushNamed(
                    context, CanteenOverviewScreen.routeName);
              },
              Feature.canteen,
            ));
    featureButtonMap.putIfAbsent(
        Feature.job_market,
        () => _buildDraggableFeatureNavButton(
              'assets/icons/nav_menu/work_briefcase.png',
              _loc.reorderable_feature_nav_job_market.toUpperCase(),
              () async {
                await Navigator.pushNamed(context, JobMarketScreen.routeName);
              },
              Feature.job_market,
            ));
    featureButtonMap.putIfAbsent(
        Feature.busplans,
        () => _buildDraggableFeatureNavButton('assets/icons/nav_menu/bus.png',
                _loc.reorderable_feature_nav_bus_schedule.toUpperCase(),
                () async {
              await Navigator.pushNamed(
                  context, BusConnectionOverviewScreen.routeName);
            }, Feature.busplans));
    featureButtonMap.putIfAbsent(
        Feature.useful_links,
        () => _buildDraggableFeatureNavButton('assets/icons/nav_menu/link.png',
                _loc.reorderable_feature_nav_useful_links.toUpperCase(),
                () async {
              await Navigator.pushNamed(context, UsefulLinksScreen.routeName);
            }, Feature.useful_links));
    featureButtonMap.putIfAbsent(
        Feature.ur_walking,
        () => _buildDraggableFeatureNavButton(
                'assets/icons/nav_menu/walking.png',
                _loc.reorderable_feature_nav_campus_navigation.toUpperCase(),
                () async {
              await Navigator.pushNamed(
                context,
                WebviewScreen.routeName,
                arguments: WebViewScreenArguments(
                  title: _loc.reorderable_feature_nav_campus_navigation
                      .toUpperCase(),
                  url: APIConfig.urWalkingUrl,
                ),
              );
            }, Feature.ur_walking));
    return featureButtonMap;
  }

  @override
  void initState() {
    for (final Feature feature in Feature.values) {
      // map animations to features
      _shakeAnimationControllersMap.putIfAbsent(
          feature,
          () => AnimationController(
              vsync: this, duration: const Duration(seconds: 2)));

      _swapAnimationControllersMap.putIfAbsent(
          feature,
          () => [
                // x-axis
                AnimationController(
                    vsync: this, duration: const Duration(milliseconds: 150)),
                // y-axis
                AnimationController(
                    vsync: this, duration: const Duration(milliseconds: 150))
              ]);
      // set moving direction of each features x and y axis
      _animationDirectionsMap.putIfAbsent(feature, () => [1, 1]);

      // initially each widget is visible
      _opacityMap.putIfAbsent(feature, () => 1.0);
    }
    super.initState();
  }

  @override
  void dispose() {
    // dispose animation controller to prevent possible leaks
    // _shakeAnimationController.dispose();
    for (final AnimationController controller
        in _shakeAnimationControllersMap.values) {
      controller.dispose();
    }
    for (final List<AnimationController> controllers
        in _swapAnimationControllersMap.values) {
      for (final AnimationController controller in controllers) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  List<Widget> _buildFeatureRows() {
    final List<Widget> rows = [];
    for (var i = 0; i < navButtonList.length; i = i + featuresPerRow) {
      final List<Widget> features = [];
      features.add(navButtonList.elementAt(i));
      // Fill up the rest of the row until it is either full or no features are remaining
      for (var j = 0; j < featuresPerRow - 1; j++) {
        // Check if there is a remaining element for this row
        if (i + 1 + j <= (navButtonList.length - 1)) {
          features.add(navButtonList.elementAt(i + 1 + j));
        }
      }
      rows.add(Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: features));
    }
    return rows;
  }

  int _getTotalPageAmount() =>
      (navButtonList.length / (featureRowsPerPage * featuresPerRow)).ceil();

  int _getIndexOfLastRowOfPage(int currentIndex, int remaingFeatureAmount) {
    final int rowsNeededForRemainingFeatures =
        (remaingFeatureAmount / featuresPerRow).ceil();
    // Do all remaining rows fit on the current page?
    if (rowsNeededForRemainingFeatures <= featureRowsPerPage) {
      // If so, the index of the last row of the page is the index for the last feature of the page divided by the features per row
      final int indexOfLastFeatureOfPage = navButtonList.length - 1;
      return (indexOfLastFeatureOfPage / featuresPerRow).floor();
    } else {
      // Otherwise, the index of the last row of the page depends on the current page number
      // and amount of rows per page
      return ((currentIndex + 1) * featureRowsPerPage) - 1;
    }
  }

  // Builds the pages / columns and fills them with the feature navigation buttons
  List<Widget> _buildColumns() {
    navButtonList = _getNavButtonList();

    final int totalPageAmount = _getTotalPageAmount();
    final List<Widget> featureRows = _buildFeatureRows();
    final List<Widget> columns = [];

    const int featuresPerPage = featureRowsPerPage * featuresPerRow;

    for (int i = 0; i < totalPageAmount; i++) {
      List<Widget> rowsToAdd = [];
      // First, the election button is added as the first element of the page / column if it is not null (meaning the election is active)
      if (widget.electionButton != null) {
        rowsToAdd = [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              widget.electionButton,
              const Padding(padding: EdgeInsets.only(top: 10)),
            ],
          )
        ];
      }
      final int remainingFeatureAmount =
          navButtonList.length - i * featuresPerPage;
      final int indexOfLastRowOfPage =
          _getIndexOfLastRowOfPage(i, remainingFeatureAmount);
      rowsToAdd.addAll(featureRows.getRange(
          i * featureRowsPerPage, indexOfLastRowOfPage + 1));
      columns.add(Column(
        children: <Widget>[
          const Padding(padding: EdgeInsets.only(top: 10)),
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
    return columns;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return BlocBuilder(
      bloc: BlocProvider.of<FeatureButtonOrderBloc>(context),
      builder: (BuildContext context, FeatureButtonOrderState state) {
        if (!_isUpdatingBeforeAnimation) {
          if (state is FeatureButtonOrderLoaded) {
            final List<String> featureStrings = state.featureStrings ??
                _buildFeatureStringsFromFeatures(Feature.values);
            featureOrder = _buildFeatureListFromStrings(featureStrings);
          }
        }
        return _getContent();
      },
    );
  }

  Widget _getContent() {
    final List<Widget> columns = _buildColumns();

    return PageIndicatorContainer(
      align: IndicatorAlign.bottom,
      length: 2,
      indicatorSpace: 10,
      padding: EdgeInsets.fromLTRB(
          10,
          10,
          10,
          ((MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top) /
                  50) *
              1.1),
      indicatorColor: Colors.grey,
      indicatorSelectorColor: Colors.black,
      shape: IndicatorShape.circle(size: 12),
      child: PageView(
          allowImplicitScrolling: true,
          scrollDirection: Axis.horizontal,
          physics: const CustomPageViewScrollPhysics(),
          controller: controller,
          children: columns),
    );
  }
}

class CustomPageViewScrollPhysics extends ScrollPhysics {
  const CustomPageViewScrollPhysics({ScrollPhysics parent})
      : super(parent: parent);

  @override
  CustomPageViewScrollPhysics applyTo(ScrollPhysics ancestor) =>
      CustomPageViewScrollPhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => const SpringDescription(
        mass: 80,
        stiffness: 100,
        damping: 1,
      );
}
