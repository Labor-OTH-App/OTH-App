import 'dart:math';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import "package:collection/collection.dart";
import 'package:intl/intl.dart';
import 'package:oth_app/helpers/mensaplan_helper.dart';
import 'package:oth_app/models/mensaplan_objects.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MensaOverviewScreen extends StatefulWidget {
  static const routeName = "/mensaplan";

  @override
  State<StatefulWidget> createState() {
    return _MensaMensaOverviewScreenState();
  }
}

class _MensaMensaOverviewScreenState extends State<MensaOverviewScreen> {
  final MensaplanHelper _mensaplanHelper = new MensaplanHelper();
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
      var openingDates = _mensaplanHelper.getOpeningDates();
      for (var canteen in canteens) {
        var canteenDates = canteen.dates.map((e) => DateTime.parse(e.date));
        for (var date in openingDates) {
          if (!canteenDates.contains(date)) {
            addDateOnRightPosition(canteen, date);
          }
        }
      }
    }).then((_) {
      selectedDate = _getFirstDateOrNull();
    });
/*    foodListController.addListener(() {
      setState(() {
        var page = foodListController.page;
        var pageAsInt = page.toInt();

        if (page - pageAsInt.toDouble() == 0.0) {
          var indexOfDate = selectedCanteen.dates
              .map((e) => e.date)
              .toList()
              .indexOf(selectedDate.date);
          selectedDate = selectedCanteen.dates[indexOfDate];
          print('Index Date ' + indexOfDate.toString());

          print('Index Page: ' + foodListController.page.toInt().toString());
        }
      });
    });*/
  }

  Widget getCanteenDropdown(List<Canteen> canteens) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: Container(
        decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.all(Radius.circular(8))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                selectedCanteen.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    letterSpacing: 1.5,
                    fontSize: 18,
                    fontWeight: FontWeight.normal),
              ),
            ),
            PopupMenuButton<Canteen>(
              icon: Transform.rotate(
                  angle: 90 * pi / 180,
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                    ),
                    onPressed: null,
                  )),
              itemBuilder: (BuildContext context) =>
                  _getCanteenPopupItems(canteens),
              onSelected: _select,
              initialValue: selectedCanteen,
            ),
          ],
        ),
      ),
    );
  }

  Widget getDateDropdown() {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: Container(
        decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.all(Radius.circular(8))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            IconButton(
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                ),
                color: Theme.of(context).primaryColor,
                onPressed: () {
                  var dates = selectedCanteen.dates;
                  var currentPage = foodListController.page.toInt();
                  if (currentPage > 0) {
                    selectedDate = dates[currentPage - 1];
                    foodListController.previousPage(
                        duration: Duration(milliseconds: 250),
                        curve: Curves.ease);
                  }
                }),
            Expanded(
              child: Text(
                formatDate(selectedDate.date),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    letterSpacing: 1.5,
                    fontSize: 18,
                    fontWeight: FontWeight.normal),
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
              ),
              color: Theme.of(context).primaryColor,
              onPressed: () {
                var dates = selectedCanteen.dates;
                var currentPage = foodListController.page.toInt();
                if (currentPage + 1 < dates.length) {
                  selectedDate = dates[currentPage + 1];
                  foodListController.nextPage(
                      duration: Duration(milliseconds: 250),
                      curve: Curves.ease);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _pageChanged(int newPage) {
    setState(() {
      selectedDate = selectedCanteen.dates[newPage];
    });
  }

  @override
  Widget build(BuildContext context) {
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

  AppBar _getAppBar() {
    return AppBar(
      title: Center(child: Text("MENSAPLAN")),
      actions: <Widget>[
        PopupMenuButton(
          icon: const Icon(Icons.info_outline),
          tooltip: 'Inhaltsstoffe',
          itemBuilder: (BuildContext context) => _getFoodIngredients(),
        )
      ],
    );
  }

  List<PopupMenuItem> _getFoodIngredients() {
    var ingredients = [
      Ingredient("Schwein", getIconFor("Schweinefleisch")),
      Ingredient("Rind", getIconFor("Rindfleisch")),
      Ingredient("Geflügel", getIconFor("Geflügel")),
      Ingredient("Lamm", getIconFor("Lamm")),
      Ingredient("Wild", getIconFor("Wild")),
      Ingredient("Meerestier", getIconFor("Fisch")),
      Ingredient("Alkohol", getIconFor("Alkohol")),
      Ingredient("Mensa Vital", getIconFor("Mensa Vital")),
      Ingredient("Aktionsgericht", getIconFor("Aktionsgericht")),
      Ingredient(
          "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen",
          getIconFor(
              "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen")),
      Ingredient("Vegetarisch", getIconFor("vegetarisch")),
      Ingredient("Vegan", getIconFor("vegan")),
    ];

    return ingredients
        .map((ingredient) => PopupMenuItem(
              child: Row(children: <Widget>[
                Container(
                    margin: EdgeInsets.only(right: 8),
                    child: IconTheme(
                      data:
                          IconThemeData(color: Theme.of(context).primaryColor),
                      child: ingredient.icon,
                    )),
                Expanded(
                    child: Text(ingredient.name,
                        style:
                            TextStyle(color: Theme.of(context).primaryColor)))
              ]),
              enabled: false,
            ))
        .toList();
  }

  Widget createOfflineWidget() {
    return Center(
      child: CircularProgressIndicator(),
    );
  }

  Scaffold createOnlineWidget(List<Canteen> canteens) {
    return Scaffold(
        body: Column(
      children: <Widget>[
        Container(
          child: getCanteenDropdown(canteens),
          margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
        ),
        Container(
          child: getDateDropdown(),
          margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
        ),
        Expanded(
          child: getFoodList(),
        )
      ],
    ));
  }

  String formatDate(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    initializeDateFormatting("de", null);
    // var dateformat = new DateFormat.MEd("de");
    var dateformat = new DateFormat.MMMMEEEEd("de");
    return dateformat.format(dateTime);
  }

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
                    selectedCanteen.id, selectedDate),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Container(
                        margin: EdgeInsets.only(left: 10, right: 10),
                        child: ListView(
                          children: getFoodListWidgets(
                              groupBy(snapshot.data, (val) => val.category)),
                        ));
                  } else {
                    if (selectedDate.closed) {
                      return Center(
                          child: new Text(
                        "Mensaplan (noch) nicht verfügbar",
                      ));
                    } else {
                      return Center(
                        child: CircularProgressIndicator(),
                      );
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

  OpeningDate _getFirstDateOrNull() {
    List<OpeningDate> dates = selectedCanteen.dates;
    if (dates.isNotEmpty) {
      return dates.first;
    } else {
      return null;
    }
  }

// todo: add missing non allergens
  /**
   * An allergen will be printed below the title of the meal. For a non allergen an icon is existing and will be printed next to the meal.
   */
  bool isAllergen(String allergen) {
    var nonAllergens = [
      "Geflügel",
      "Schweinefleisch",
      "Rindfleisch",
      "Lamm",
      "Wild",
      "Mensa Vital",
      "Fisch",
      "Alkohol",
      "Mensa Vital",
      "Aktionsgericht",
      "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen",
      "vegetarisch",
      "vegan",
    ];
    return !nonAllergens.contains(allergen);
  }

  ImageIcon getIconFor(String name) {
    switch (name) {
      case "Rindfleisch":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/cow.png"));
      case "Schweinefleisch":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/pig.png"));
      case "Geflügel":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/chicken.png"));
      case "Alkohol":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/alcohol.png"));
      case "Lamm":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/lamb.png"));
      case "Wild":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/deer.png"));
      case "Fisch":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/fish.png"));

      case "Mensa Vital":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/vital.png"));
      case "Aktionsgericht":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/action.png"));
      case "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/bio.png"));

      case "vegetarisch":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/leaf.png"));
      case "vegan":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/leaf-1.png"));
    }
  }

  Text formatAllergens(Set<String> allergens) {
    var formattedAllergens = "";
    for (var allergen in allergens) {
      if (isAllergen(allergen)) {
        if (formattedAllergens.isEmpty) {
          formattedAllergens = "A: ";
        }
        formattedAllergens = formattedAllergens + " " + allergen;
      }
    }
    return Text(formattedAllergens,
        style: TextStyle(
            color: Colors.grey, fontSize: 14, fontWeight: FontWeight.normal));
  }

  Widget getTrailingOfFood(Food food) {
    return Column(
      children: <Widget>[
        formatFoodPrice(food.foodPrice.student),
        Row(
          children: getIngredientIconsFor(food),
          mainAxisSize: MainAxisSize.min,
        )
      ],
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    );
  }

  List<IconTheme> getIngredientIconsFor(Food food) {
    var icons = <IconTheme>[];
    for (var ingredient in food.ingredients.toSet()) {
      if (!isAllergen(ingredient)) {
        var icon = getIconFor(ingredient);
        icons.add(IconTheme(
          data: IconThemeData(color: Theme.of(context).primaryColor),
          child: icon,
        ));
      }
    }
    return icons;
  }

  Text formatFoodPrice(double student) {
    var price = student.toString();
    return Text(
      price + "0€",
    );
  }

  List<Widget> getFoodListWidgets(Map<dynamic, List<Food>> groupedFood) {
    var widgetList = <Widget>[];
    if (groupedFood.containsKey("Suppe")) {
      widgetList.addAll(getFoodGroup("Suppe", groupedFood));
    }
    if (groupedFood.containsKey("Hauptgerichte")) {
      widgetList.addAll(getFoodGroup("Hauptgerichte", groupedFood));
    }
    if (groupedFood.containsKey("Beilagen")) {
      widgetList.addAll(getFoodGroup("Beilagen", groupedFood));
    }
    if (groupedFood.containsKey("Nachspeisen")) {
      widgetList.addAll(getFoodGroup("Nachspeisen", groupedFood));
    }
    return widgetList;
  }

  List<Widget> getFoodGroup(String group, Map<dynamic, List<Food>> food) {
    var widgetList = <Widget>[];
    widgetList.add(Card(
        child: Container(
      decoration: BoxDecoration(
        color: Colors.grey,
        boxShadow: [
          BoxShadow(
            blurRadius: 2.0,
          )
        ],
      ),
      child: Text(group,
          //style: Theme.of(context).textTheme.subtitle,
          style: TextStyle(
              color: Theme.of(context).primaryColor,
              fontSize: 16,
              fontWeight: FontWeight.normal)),
      padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
    )));
    for (var food in food[group]) {
      var card = Card(
        child: Container(
          decoration: new BoxDecoration(
            color: Colors.white,
          ),
          child: ListTile(
            title: Text(food.name,
                style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontSize: 16,
                    fontWeight: FontWeight.normal)),
            subtitle: formatAllergens(food.ingredients.toSet()),
            trailing: getTrailingOfFood(food),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
          ),
        ),
      );
      widgetList.add(card);
    }
    return widgetList;
  }

  List<PopupMenuItem<Canteen>> _getCanteenPopupItems(List<Canteen> canteens) {
    return canteens
        .map((canteen) => PopupMenuItem<Canteen>(
              value: canteen,
              child: Text(canteen.name,
                  style: TextStyle(color: Theme.of(context).primaryColor)),
            ))
        .toList();
  }

  void _select(Canteen canteen) {
    setState(() {
      selectedCanteen = canteen;
      if (_prefs != null) {
        _prefs.setInt(recentSelectedCanteen, selectedCanteen.id);
      }
      var canteenDates = selectedCanteen.dates.map((e) => e.date).toList();
      var indexOfDate = canteenDates.indexOf(selectedDate.date);
      foodListController.jumpToPage(indexOfDate);
    });
  }

  void addDateOnRightPosition(Canteen selectedCanteen, DateTime dateTime) {
    var formattedDate = new DateFormat("yyyy-MM-dd", null).format(dateTime);

    OpeningDate date = new OpeningDate(formattedDate, true);
    var canteenDates = selectedCanteen.dates;
    for (var i = 0; i < canteenDates.length; i++) {
      var dateAtIndex = DateTime.parse(canteenDates[i].date);
      if (dateAtIndex.isAfter(dateTime)) {
        selectedCanteen.dates.insert(i, date);
        return;
      }
    }
    canteenDates.insert(canteenDates.length, date);
  }
}
