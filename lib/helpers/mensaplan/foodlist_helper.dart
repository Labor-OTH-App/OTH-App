import 'package:flutter/material.dart';
import 'package:oth_app/models/mensaplan/food.dart';
import 'package:oth_app/models/mensaplan/ingredient.dart';

class FoodlistHelper {
  static const nonAllergens = [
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
  final primaryColorOfTheme;

  FoodlistHelper(this.primaryColorOfTheme);

  ///
  /// An allergen will be printed below the title of the meal. For a non allergen an icon is existing and will be printed next to the meal.
  ///
  bool isAllergen(String allergen) {
    return !nonAllergens.contains(allergen);
  }

  List<PopupMenuItem> getFoodIngredients() {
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
                      data: IconThemeData(color: primaryColorOfTheme),
                      child: ingredient.icon,
                    )),
                Expanded(
                    child: Text(ingredient.name,
                        style: TextStyle(color: primaryColorOfTheme)))
              ]),
              enabled: false,
            ))
        .toList();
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
      default:
        return ImageIcon(
            AssetImage("assets/icons/mensaplan_ingredients/leaf-1.png"));
    }
  }

  List<Widget> getFoodGroup(String group, Map<dynamic, List<Food>> foodlist) {
    var widgetList = <Widget>[];
    widgetList.add(Stack(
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
    ));

    widgetList.addAll(
        foodlist[group].map((food) => Card(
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
              subtitle: formatAllergens(food.ingredients.toSet()),
              trailing: getTrailingOfFood(food),
              contentPadding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
            ),
          ),
        ))
    );

    return widgetList;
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
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    );
  }

  List<IconTheme> getIngredientIconsFor(Food food) {
    var ingredients = food.ingredients.toSet();
    if (ingredients.contains('vegetarisch') && ingredients.contains('vegan')) {
      ingredients.remove('vegetarisch');
    }

    return ingredients
        .where((ingredient) => !isAllergen(ingredient))
        .map((ingredient) =>
        IconTheme(
          data: IconThemeData(color: primaryColorOfTheme),
          child: getIconFor(ingredient),
        ))
        .toList();
  }

  Text formatAllergens(Set<String> allergens) {
    var formattedAllergens = "";
    for (var allergen in allergens) {
      if (isAllergen(allergen)) {
        if (formattedAllergens.isNotEmpty) {
          formattedAllergens = formattedAllergens + ", ";
        }
        formattedAllergens = formattedAllergens + allergen;
      }
    }
    return Text(formattedAllergens,
        style: TextStyle(
            color: Colors.grey, fontSize: 14, fontWeight: FontWeight.normal));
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

  Text formatFoodPrice(double studentPrice) {
    var price = studentPrice.toString();
    if (studentPrice == 0) {
      return Text("n.a.");
    } else {
      return Text(price + "0€");
    }
  }
}
