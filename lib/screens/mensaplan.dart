import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/helpers/mensaplan_helper.dart';
import 'package:oth_app/models/MensaplanObjects.dart';

class MensaOverviewScreen extends StatefulWidget {
  static const routeName = "/mensaplan";

  @override
  State<StatefulWidget> createState() {
    return _MensaMensaOverviewScreenState();
  }
}

class _MensaMensaOverviewScreenState extends State<MensaOverviewScreen> {
  final MensaplanHelper _mensaplanHelper = new MensaplanHelper();

  Future<List<Canteen>> futureCanteens;
  Canteen selectedCanteen;
  String selectedDate;
  PageController foodListController = PageController();


  @override
  void initState() {
    super.initState();
    futureCanteens = _mensaplanHelper.fetchCanteens();
    futureCanteens.then((canteens) {
      selectedCanteen = canteens.first;
    }).then((_) {
      selectedDate = _getFirstDateOrNull();
    });
    foodListController.addListener(() {
      setState(() {
        selectedDate = selectedCanteen.dates[foodListController.page.toInt()];
      });
    });
  }

  DropdownButton<Canteen> getCanteenDropdown(List<Canteen> canteens) {
    return DropdownButton<Canteen>(
      hint: Text("Ort:"),
      items: canteens.map((c) {
        return new DropdownMenuItem<Canteen>(
          value: c,
          child: new Text(c.name),
        );
      }).toList(),
      onChanged: (Canteen canteen) {
        setState(() {
          selectedCanteen = canteen;
          if (!selectedCanteen.dates.contains(selectedDate)) {
            selectedDate = _getLastDateOrNull();
            if (selectedDate != null) {
              foodListController.jumpToPage(selectedCanteen.dates.indexOf(selectedDate));
            }
          }
        });
      },
      value: selectedCanteen,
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
                  setState(() {
                    var dates = selectedCanteen.dates;
                    var currentPage = foodListController.page.toInt();
                    if (currentPage > 0) {
                      selectedDate = dates[currentPage - 1];
                      foodListController.jumpToPage(currentPage - 1);
                    }
                  });
                }),
            Expanded(
              child: Text(
                  formatDate(selectedDate),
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
                setState(() {
                  var dates = selectedCanteen.dates;
                  var currentPage = foodListController.page.toInt();
                  if (currentPage + 1 < dates.length) {
                    selectedDate = dates[currentPage + 1];
                    foodListController.jumpToPage(currentPage + 1);
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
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
      //Ingredient("Alkohol", getIconFor("Alkohol")),
      //Ingredient("Lamm", getIconFor("Lamm")),
      //Ingredient("Wild", getIconFor("Wild")),
      Ingredient("Meerestier", getIconFor("Fisch")),
      Ingredient("Vegetarisch", getIconFor("vegetarisch")),
      Ingredient("Vegan", getIconFor("vegan")),
    ];

    return ingredients
        .map((ingredient) => PopupMenuItem(
              child: Row(children: <Widget>[
                Container(
                    margin: EdgeInsets.only(right: 8),
                    child: IconTheme(
                      data: IconThemeData(color: Colors.black),
                      child: ingredient.icon,
                    )),
                Text(ingredient.name, style: TextStyle(color: Colors.black))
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
      appBar: AppBar(
        actions: <Widget>[
          Expanded(
            flex: 1,
            child: getCanteenDropdown(canteens),
          ),
          Expanded(
            flex: 1,
            //child: dates,
            child: getDateDropdown(),
          )
        ],
      ),
      body: getFoodList(),
    );
  }

  String formatDate(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    return DateFormat("E, d.M").format(dateTime);
  }

  Widget getFoodList() {
    if (selectedDate != null && selectedCanteen != null) {
      return PageView.builder(
          controller: foodListController,
          itemCount: selectedCanteen.dates.length,
          itemBuilder: (context, position) {
            return Container(
              child: FutureBuilder<List<Food>>(
                future: _mensaplanHelper.fetchFood(
                    selectedCanteen.id, selectedDate),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return GroupedListView<Food, String>(
                      elements: snapshot.data,
                      groupBy: (element) => element.category,
                      groupSeparatorBuilder: (element) => Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            element,
                            style: Theme.of(context).textTheme.subtitle,
                          )),
                      itemBuilder: (context, element) => ListTile(
                        title: Text(element.name),
                        subtitle: formatAllergens(element.ingredients.toSet()),
                        trailing: getTrailingOfFood(element),
                      ),
                    );
                  } else {
                    return Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                },
              ),
            );
          });
    } else {
      return Text("Keine Daten verfügbar");
    }
  }

  String _getFirstDateOrNull() {
    List<String> dates = selectedCanteen.dates;
    if (dates.isNotEmpty) {
      return dates.first;
    } else {
      return null;
    }
  }

  String _getLastDateOrNull() {
    List<String> dates = selectedCanteen.dates;
    if (dates.isNotEmpty) {
      return dates.last;
    } else {
      return null;
    }
  }

  /**
   * An allergen will be printed below the title of the meal. For a non allergen an icon is existing and will be printed next to the meal.
   */
  bool isAllergen(String allergen) {
    var nonAllergens = [
      "vegetarisch",
      "vegan",
      "Geflügel",
      "Schweinefleisch",
      "Rindfleisch",
      "Fisch",
      "Alkohol"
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
      //case "Alkohol": return ImageIcon(AssetImage("assets/icons/mensaplan_ingredients/chicken.png"));
      //case "Lamm": return ImageIcon(AssetImage("assets/icons/mensaplan_ingredients/chicken.png"));
      //case "Wild": return ImageIcon(AssetImage("assets/icons/mensaplan_ingredients/chicken.png"));
      case "Fisch":
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/fish.png"));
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
    return Text(formattedAllergens);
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

  List<ImageIcon> getIngredientIconsFor(Food food) {
    var icons = <ImageIcon>[];
    for (var ingredient in food.ingredients.toSet()) {
      if (!isAllergen(ingredient)) {
        icons.add(getIconFor(ingredient));
      }
    }
    return icons;
  }

  Text formatFoodPrice(double student) {
    var price = student.toString();
    return Text(price + "0€");
  }
}
