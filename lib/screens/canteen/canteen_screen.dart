import 'dart:math';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import "package:collection/collection.dart";
import 'package:intl/intl.dart';
import 'package:oth_app/helpers/mensaplan/foodlist_helper.dart';
import 'package:oth_app/helpers/mensaplan/mensaplan_helper.dart';
import 'package:oth_app/models/mensaplan/canteen.dart';
import 'package:oth_app/models/mensaplan/food.dart';
import 'package:oth_app/models/mensaplan/opening_date.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CanteenOverviewScreen extends StatefulWidget {
  static const routeName = "/canteen";

  @override
  State<StatefulWidget> createState() {
    return _CanteenOverviewScreenState();
  }
}

class _CanteenOverviewScreenState extends State<CanteenOverviewScreen> {
  final MensaplanHelper _mensaplanHelper = new MensaplanHelper();
  FoodlistHelper _foodlistHelper;

  var primaryColorOfTheme;

  SharedPreferences _prefs;
  static const recentSelectedCanteen = "SELECTED_CANTEEN";

  Future<List<Canteen>> futureCanteens;
  Canteen selectedCanteen;
  OpeningDate selectedDate;
  PageController foodListController = PageController();

  @override
  void initState() {
    super.initState();
    futureCanteens = _mensaplanHelper.fetchCanteens();
    futureCanteens.then((canteens) async {
      _prefs = await SharedPreferences.getInstance();
      if (_prefs.containsKey(recentSelectedCanteen)) {
        var key = _prefs.getInt(recentSelectedCanteen);
        selectedCanteen = canteens.firstWhere((x) => x.id == key,
            orElse: () => canteens.first);
      } else {
        selectedCanteen = canteens.first;
      }
    }).then((_) {
      selectedDate = _getFirstDateOrNull();
    });
  }

  @override
  Widget build(BuildContext context) {
    primaryColorOfTheme = Theme.of(context).primaryColor;
    _foodlistHelper = new FoodlistHelper(primaryColorOfTheme);
    return FutureBuilder<List<Canteen>>(
        future: futureCanteens,
        builder: (context, snapshot) {
          return Scaffold(
              appBar: _getAppBar(),
              body: snapshot.hasData
                  ? createOnlineWidget(snapshot.data)
                  : createOfflineWidget());
        });
  }

  Widget createOfflineWidget() {
    return getMensaplanLoadingIndicator('Lade Mensaplan...');
  }

  Scaffold createOnlineWidget(List<Canteen> canteens) {
    return Scaffold(
        body: Column(
        children: <Widget>[
          Container(
            child: createCanteenSelectionButton(canteens),
            margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Container(
            child: createDateNavigationBox(),
            margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Expanded(
            child: getFoodList(),
          )
        ],
      ),
    );
  }

  ///*********************************
  ///             APP BAR
  ///*********************************

  AppBar _getAppBar() {
    return AppBar(
      title: Center(child: Text("MENSAPLAN")),
      actions: <Widget>[
        PopupMenuButton(
          icon: const Icon(Icons.info_outline),
          tooltip: 'Inhaltsstoffe',
          itemBuilder: (BuildContext context) =>
              _foodlistHelper.getFoodIngredients(),
        )
      ],
    );
  }

  ///*********************************
  ///        CANTEEN SELECTION
  ///*********************************

  Widget createCanteenSelectionDialog(List<Canteen> canteens) {
    return AlertDialog(
      title: Text("Wähle deine Mensa"),
      content: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.6,
          width: MediaQuery.of(context).size.height * 0.9,
          child: ListView.builder(
            itemCount: canteens.length,
            itemBuilder: (context, index) {
              return RadioListTile(
                title: Text(canteens[index].name),
                activeColor: Colors.black,
                value: canteens[index],
                groupValue: selectedCanteen,
                onChanged: (canteen) => _select(canteen),
                controlAffinity: ListTileControlAffinity.trailing,
              );
            },
          ),
        ),
      ),
      actions: <Widget>[
        FlatButton(
          child: Text("Ok", style: TextStyle(color: Colors.black)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget createCanteenSelectionButton(List<Canteen> canteens) {
    return Container(
        decoration: BoxDecoration(
          color: primaryColorOfTheme,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: InkWell(
          child: Padding(
            padding: const EdgeInsets.all(2.5),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    selectedCanteen.name,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: _getTextStyle(Colors.white, 18),
                  ),
                ),
                Transform.rotate(
                  angle: 90 * pi / 180,
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                    ),
                    onPressed: null,
                  ),
                ),
              ],
            ),
          ),
          onTap: () => showDialog(
            context: context,
            builder: (ctx) => createCanteenSelectionDialog(canteens),
          ),
        ),
    );
  }

  void _select(Canteen canteen) {
    setState(() {
      selectedCanteen = canteen;
      if (_prefs != null) {
        _prefs.setInt(recentSelectedCanteen, selectedCanteen.id);
      }
    });
    Navigator.of(context).pop();
  }

  TextStyle _getTextStyle(Color color, double fontSize) {
    return TextStyle(
        color: color,
        letterSpacing: 1.5,
        fontSize: fontSize,
        fontWeight: FontWeight.normal);
  }

  ///*********************************
  ///      DATE NAVIGATION BOX
  ///*********************************

  Widget createDateNavigationBox() {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: Container(
        decoration: BoxDecoration(
            color: primaryColorOfTheme,
            borderRadius: BorderRadius.all(Radius.circular(8))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: createWidgetsOfDateNavigationBox(),
        ),
      ),
    );
  }

  List<Widget> createWidgetsOfDateNavigationBox() {
    var widgetList = <Widget>[];
    var color;
    var isDisabled;
    if (selectedCanteen != null &&
        selectedDate != null &&
        _mensaplanHelper.getIndexOfOpeningDate(selectedCanteen, selectedDate) >
            0) {
      color = Colors.white;
      isDisabled = false;
    } else {
      color = Colors.black;
      isDisabled = true;
    }
    widgetList.add(IconButton(
        icon: Icon(Icons.arrow_back_ios),
        color: color,
        onPressed: () {
          if (!isDisabled) {
            foodListController.previousPage(
                duration: Duration(milliseconds: 250), curve: Curves.ease);
          }
        }));

    widgetList.add(Expanded(
      child: Text(
        formatDate(selectedDate.date),
        textAlign: TextAlign.center,
        style: TextStyle(
            color: Colors.white,
            letterSpacing: 1.5,
            fontSize: 18,
            fontWeight: FontWeight.normal),
      ),
    ));

    if (selectedCanteen == null ||
        selectedDate == null ||
        _mensaplanHelper.getIndexOfOpeningDate(selectedCanteen, selectedDate) <
            (selectedCanteen.dates.length - 1)) {
      color = Colors.white;
      isDisabled = false;
    } else {
      color = Colors.black;
      isDisabled = true;
    }

    widgetList.add(IconButton(
      icon: Icon(Icons.arrow_forward_ios),
      color: color,
      onPressed: () {
        if (!isDisabled) {
          foodListController.nextPage(
              duration: Duration(milliseconds: 250), curve: Curves.ease);
        }
      },
    ));

    return widgetList;
  }

  String formatDate(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    initializeDateFormatting("de", null);
    // var dateformat = new DateFormat.MEd("de");
    var dateformat = new DateFormat.MMMMEEEEd("de");
    return dateformat.format(dateTime);
  }

  OpeningDate _getFirstDateOrNull() {
    List<OpeningDate> dates = selectedCanteen.dates;
    if (dates.isNotEmpty) {
      return dates.first;
    } else {
      return null;
    }
  }

  /*********************************
   *          FOODLIST
   *********************************/

  Widget getFoodList() {
    if (selectedDate != null && selectedCanteen != null) {
      return PageView.builder(
          onPageChanged: _pageChanged,
          controller: foodListController,
          itemCount: selectedCanteen.dates.length,
          itemBuilder: (context, position) {
            return Container(
              child: FutureBuilder<List<Food>>(
                future: _mensaplanHelper.fetchFood(
                    selectedCanteen, selectedDate, position),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data.isNotEmpty) {
                    return Container(
                        margin: EdgeInsets.only(left: 10, right: 10),
                        child: ListView(
                          children: _foodlistHelper.getFoodListWidgets(
                              groupBy(snapshot.data, (val) => val.category)),
                        ));
                  } else {
                    if (!snapshot.hasError &&
                        snapshot.hasData &&
                        snapshot.data.isEmpty) {
                      return Center(
                          child: new Text(
                        "Mensaplan (noch) nicht verfügbar",
                      ));
                    } else if(snapshot.hasError
                        && snapshot.connectionState == ConnectionState.done
                        && !snapshot.error.toString().contains("The position and selected date do not match")) {
                      return _getErrorContent();
                    } else {
                      return getMensaplanLoadingIndicator('Lade Essen...');
                    }
                  }
                },
              ),
            );
          });
    } else {
      return Text("Keine Daten verfügbar");
    }
  }

  void _pageChanged(int newPage) {
    setState(() {
      selectedDate = selectedCanteen.dates[newPage];
    });
  }

  /*********************************
   *          GENERAL
   *********************************/

  Center getMensaplanLoadingIndicator(String text) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          LoadingIndicator(context).get(),
          SizedBox(
            height: 10.0,
          ),
          Text(text, style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text("Ups! Es ist leider ein Fehler aufgetreten.\nProbier's später nochmal.", textAlign: TextAlign.center,),
    );
  }
}
