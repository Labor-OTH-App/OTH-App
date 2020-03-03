import 'package:flutter/material.dart';
import 'package:oth_app/models/mensaplan_objects.dart';

class FoodlistHelper {
  final primaryColorOfTheme;

  FoodlistHelper(this.primaryColorOfTheme);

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

  /**
   * An allergen will be printed below the title of the meal. For a non allergen an icon is existing and will be printed next to the meal.
   */
  bool isAllergen(String allergen) {
    const nonAllergens = [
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
              color: primaryColorOfTheme,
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
            dense: true,
            title: Text(food.name,
                style: TextStyle(
                    color: primaryColorOfTheme,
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
    var icons = <IconTheme>[];
    var ingredients = food.ingredients.toSet();
    if (ingredients.contains('vegetarisch') && ingredients.contains('vegan')) {
      ingredients.remove('vegetarisch');
    }
    for (var ingredient in ingredients) {
      if (!isAllergen(ingredient)) {
        var icon = getIconFor(ingredient);
        icons.add(IconTheme(
          data: IconThemeData(color: primaryColorOfTheme),
          child: icon,
        ));
      }
    }
    return icons;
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
