import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import "package:collection/collection.dart";
import 'package:intl/intl.dart';
import 'package:oth_app/helpers/mensaplan/foodlist_helper.dart';
import 'package:oth_app/helpers/mensaplan/canteen_helper.dart';
import 'package:oth_app/models/mensaplan/canteen.dart';
import 'package:oth_app/models/mensaplan/food.dart';
import 'package:oth_app/models/mensaplan/opening_date.dart';
import 'package:oth_app/repositories/canteen_repository.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CanteenOverviewScreen extends StatefulWidget {
  static const routeName = "/canteen";

  @override
  State<StatefulWidget> createState() {
    return _CanteenOverviewScreenState();
  }
}

class _CanteenOverviewScreenState extends State<CanteenOverviewScreen> {
  final CanteenRepository _canteenRepository = CanteenRepository.instance;

  var primaryColorOfTheme;

  Canteen selectedCanteen;
  OpeningDate selectedDate;
  PageController foodListController = PageController();

  @override
  void initState() {
    super.initState();
    _canteenRepository.getStoredCanteen().then(
      (canteen) {
        setState(() {
          selectedCanteen = canteen;
          selectedDate = _getFirstDateOrNull();
        });
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    primaryColorOfTheme = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("MENSAPLAN"),
        actions: <Widget>[
          PopupMenuButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Inhaltsstoffe',
            itemBuilder: (BuildContext context) => <PopupMenuItem>[
              _buildIngredientPopupMenuButton("Schwein", "Schweinefleisch"),
              _buildIngredientPopupMenuButton("Rind", "Rindfleisch"),
              _buildIngredientPopupMenuButton("Geflügel", "Geflügel"),
              _buildIngredientPopupMenuButton("Lamm", "Lamm"),
              _buildIngredientPopupMenuButton("Wild", "Wild"),
              _buildIngredientPopupMenuButton("Meerestier", "Fisch"),
              _buildIngredientPopupMenuButton("Alkohol", "Alkohol"),
              _buildIngredientPopupMenuButton("Mensa Vital", "Mensa Vital"),
              _buildIngredientPopupMenuButton("Aktionsgericht", "Aktionsgericht"),
              _buildIngredientPopupMenuButton("DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen", "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen"),
              _buildIngredientPopupMenuButton("Vegetarisch", "vegetarisch"),
              _buildIngredientPopupMenuButton("Vegan", "vegan"),
            ]
          )
        ],
      ),
      body: Column(
        children: <Widget>[
          Container(
            child: createCanteenSelectionButton(_canteenRepository.getCanteens()),
            margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Container(
            child: createDateNavigationBox(),
            margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Expanded(
            child: _buildFoodList(),
          )
        ],
      ),
    );
  }

  /// ********************************
  ///             APP BAR
  /// ********************************
  Widget _buildIngredientPopupMenuButton(String ingredientName, String ingredientIconName) {
    return PopupMenuItem(
      child: Row(children: <Widget>[
        Container(
            margin: EdgeInsets.only(right: 8),
            child: IconTheme(
              data: IconThemeData(color: primaryColorOfTheme),
              child:  ImageIcon(AssetImage(FoodListHelper.getIconPathFor(ingredientIconName))),
            )),
        Expanded(
            child: Text(ingredientName,
                style: TextStyle(color: primaryColorOfTheme)))
      ]),
      enabled: false,
    );
  }

  /// ********************************
  ///        CANTEEN SELECTION
  /// ********************************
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
                groupValue: canteens.firstWhere((canteen) => canteen.id == selectedCanteen.id),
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
      height: 40,
      child: InkWell(
        child: Padding(
          padding: const EdgeInsets.all(2.5),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  selectedCanteen == null ? "" : selectedCanteen.name,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: _getTextStyle(Colors.white, 18),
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
    });
    _canteenRepository.storeSelectedCanteen(canteen);
    Navigator.of(context).pop();
  }

  TextStyle _getTextStyle(Color color, double fontSize) {
    return TextStyle(
        color: color,
        letterSpacing: 1.5,
        fontSize: fontSize,
        fontWeight: FontWeight.normal);
  }

  /// ********************************
  ///      DATE NAVIGATION BOX
  /// ********************************
  Widget createDateNavigationBox() {
    return Container(
      decoration: BoxDecoration(
          color: primaryColorOfTheme,
          borderRadius: BorderRadius.all(Radius.circular(8))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: createWidgetsOfDateNavigationBox(),
      ),
    );
  }

  List<Widget> createWidgetsOfDateNavigationBox() {
    var widgetList = <Widget>[];
    var color;
    var isDisabled;
    if (selectedCanteen != null &&
        selectedDate != null &&
        CanteenHelper.getIndexOfOpeningDate(selectedCanteen, selectedDate) >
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
        selectedDate == null ? "" : formatDate(selectedDate.date),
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
        CanteenHelper.getIndexOfOpeningDate(selectedCanteen, selectedDate) <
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
    var dateformat = new DateFormat.EEEE("de").add_MMMd();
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

  /// ********************************
  ///             FOODLIST
  /// ********************************
  Widget _buildFoodList() {
    if (selectedDate != null && selectedCanteen != null) {
      return PageView.builder(
          onPageChanged: _pageChanged,
          controller: foodListController,
          itemCount: selectedCanteen.dates.length,
          itemBuilder: (context, position) {
            return Container(
              child: FutureBuilder<List<Food>>(
                future: _canteenRepository.fetchFood(
                    selectedCanteen, selectedDate, position),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data.isNotEmpty) {
                    return Container(
                        margin: EdgeInsets.only(left: 10, right: 10),
                        child: ListView(
                          children: _buildFoodListWidgets(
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
                      return Center(child: LoadingIndicator(context).get());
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

  List<Widget> _buildFoodListWidgets(Map<dynamic, List<Food>> groupedFood) {
    var widgetList = <Widget>[];
    if (groupedFood.containsKey("Suppe")) {
      widgetList.addAll(_buildFoodGroup("Suppe", groupedFood));
    }
    if (groupedFood.containsKey("Hauptgerichte")) {
      widgetList.addAll(_buildFoodGroup("Hauptgerichte", groupedFood));
    }
    if (groupedFood.containsKey("Beilagen")) {
      widgetList.addAll(_buildFoodGroup("Beilagen", groupedFood));
    }
    if (groupedFood.containsKey("Nachspeisen")) {
      widgetList.addAll(_buildFoodGroup("Nachspeisen", groupedFood));
    }
    return widgetList;
  }

  List<Widget> _buildFoodGroup(String group, Map<dynamic, List<Food>> foodList) {
    var widgetList = <Widget>[];
    widgetList.add(
      Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4.0, 4.0, 4.0, 0.0),
            child: Container(height: 34, color: Colors.white,),
          ),
          Card(
            elevation: 4,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  child: Container(
                    child: Text(group,
                        style: TextStyle(
                            color: primaryColorOfTheme,
                            fontSize: 16,
                            fontWeight: FontWeight.normal
                        )
                    ),
                    decoration: BoxDecoration(
                      color: Color(0xffe3e3e3),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
                  ),
                ),
              ],
            ),
          ),
        ],
      )
    );

    widgetList.addAll(
        foodList[group].map((food) => Card(
          margin: const EdgeInsets.only(left: 4.0, right: 4.0, bottom: 1.0),
          elevation: 2.0,
          child: Container(
            decoration: new BoxDecoration(color: Colors.white),
            child: ListTile(
              dense: true,
              title: Text(
                  food.name,
                  style: TextStyle(
                      color: primaryColorOfTheme,
                      fontSize: 16,
                      fontWeight: FontWeight.normal)
              ),
              subtitle: Text(FoodListHelper.formatAllergens(food.ingredients.toSet()), style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.normal)),
              trailing: _buildTrailingIcon(food),
              contentPadding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
            ),
          ),
        ))
    );

    return widgetList;
  }


  Widget _buildTrailingIcon(Food food) {
    return Column(
      children: <Widget>[
        Text(FoodListHelper.formatFoodPrice(food.foodPrice.student)),
        Row(
          children: _buildIngredientIconFor(food),
          mainAxisSize: MainAxisSize.min,
        )
      ],
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    );
  }

  List<IconTheme> _buildIngredientIconFor(Food food) {
    var ingredients = food.ingredients.toSet();
    if (ingredients.contains('vegetarisch') && ingredients.contains('vegan')) {
      ingredients.remove('vegetarisch');
    }

    // Filter allergens, since those are going to be displayed differently
    var filteredIngredients = ingredients.where((ingredient) => !FoodListHelper.isAllergen(ingredient));

    return filteredIngredients.map(
      (ingredient) =>
        IconTheme(
          data: IconThemeData(color: primaryColorOfTheme),
          child: ImageIcon(AssetImage(FoodListHelper.getIconPathFor(ingredient))),
        )
    ).toList();
  }

  void _pageChanged(int newPage) {
    setState(() {
      selectedDate = selectedCanteen.dates[newPage];
    });
  }

  /// ********************************
  ///             GENERAL
  /// ********************************
  Widget _getErrorContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text("Ups! Es ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?", textAlign: TextAlign.center,),
      ),
    );
  }
}
