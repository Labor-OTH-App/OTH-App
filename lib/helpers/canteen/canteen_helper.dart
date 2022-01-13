import 'package:intl/intl.dart';

class CanteenHelper {
  static const nonAllergens = {
    "Schweinefleisch": "Schwein",
    "Rindfleisch": "Rind",
    "Geflügel": "Geflügel",
    "Lamm": "Lamm",
    "Wild": "Wild",
    "Fisch": "Meerestier",
    "Alkohol": "Alkohol",
    "Mensa Vital": "Mensa Vital",
    "Aktionsgericht": "Aktionsgericht",
    "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen":
        "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen",
    "vegetarisch": "Vegetarisch",
    "vegan": "Vegan",
  };

  static const labelingIngredients = {
    "mit Farbstoff": "1",
    "mit Konservierungsstoff": "2",
    "mit Antioxidationsmittel": "3",
    "mit Geschmacksverstärker": "4",
    "geschwefelt": "5",
    "geschwärzt": "6",
    "gewachst": "7",
    "mit Phosphat": "8",
    "mit Süssungsmittel Saccharin": "9",
    "mit Süssungsmittel Aspartam, enth. Phenylalaninquelle": "10",
    "mit Süssungsmittel Cyclamat": "11",
    "mit Süssungsmittel Acesulfam": "12",
    "chininhaltig": "13",
    "coffeinhaltig": "14",
    "gentechnisch verändert": "15",
    "enthält Sulfite": "16",
    "enthält Phenylalanin": "17"
  };

  static const labelingAllergens = {
    "Gluten": "A",
    "Weizen": "AA",
    "Roggen": "AB",
    "Gerste": "AC",
    "Hafer": "AD",
    "Dinkel": "AE",
    "Kamut": "AF",
    "Krebstiere": "B",
    "Eier": "C",
    "Fisch": "D",
    "Erdnüsse": "E",
    "Soja": "F",
    "Milch und Milchprodukte": "G",
    "Schalenfrüchte": "H",
    "Mandel": "HA",
    "Haselnuss": "HB",
    "Walnuss": "HC",
    "Cashew": "HD",
    "Pecannuss": "HE",
    "Paranuss": "HF",
    "Pistazie": "HG",
    "Macadamianuss": "HH",
    "Queenslandnuss": "HI",
    "Sellerie": "I",
    "Senf": "J",
    "Sesamsamen": "K",
    "Schwefeldioxid und Sulfite": "L",
    "Lupinen": "M",
    "Weichtiere": "N",
    "Nitrat": "O",
    "Nitritpökelsalz": "P"
  };

  static final dateFormat = DateFormat.EEEE("de").add_MMMd();

  // An allergen will be printed below the title of the meal. For a non allergen an icon is existing and will be printed next to the meal.
  static bool isAllergen(String allergen) => !nonAllergens.containsKey(allergen);

  static String getIconPathFor(String name) {
    switch (name) {
      case "Rindfleisch":
        return "assets/icons/mensaplan_ingredients/cow.png";
      case "Schweinefleisch":
        return "assets/icons/mensaplan_ingredients/pig.png";
      case "Geflügel":
        return "assets/icons/mensaplan_ingredients/chicken.png";
      case "Lamm":
        return "assets/icons/mensaplan_ingredients/lamb.png";
      case "Wild":
        return "assets/icons/mensaplan_ingredients/deer.png";
      case "Fisch":
        return "assets/icons/mensaplan_ingredients/fish.png";

      case "Alkohol":
        return "assets/icons/mensaplan_ingredients/alcohol.png";
      case "Mensa Vital":
        return "assets/icons/mensaplan_ingredients/vital.png";
      case "Aktionsgericht":
        return "assets/icons/mensaplan_ingredients/action.png";
      case "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen":
        return "assets/icons/mensaplan_ingredients/bio.png";

      case "vegetarisch":
        return "assets/icons/mensaplan_ingredients/leaf.png";
      case "vegan":
        return "assets/icons/mensaplan_ingredients/leaf-1.png";

      default:
        return null;
    }
  }

  static String formatIngredients(List<String> ingredients) {
    var  ingredientLabels = Set<String>();
    for (var ingredient in ingredients) {
      String ingredientLabel =
          labelingIngredients[ingredient] ?? labelingAllergens[ingredient];
      if (ingredientLabel != null) {
        ingredientLabels.add(ingredientLabel);
      }
    }
    ingredientLabels.toList().sort(); // sort alphabetically

    if (ingredientLabels.isNotEmpty) {
      return "(" + ingredientLabels.join(",") + ")";
    } else {
      return "";
    }
  }

  static String formatFoodPrice(double studentPrice) {
    var price = studentPrice.toString();
    if (studentPrice == 0) {
      return "n.a.";
    } else {
      return price + "0€";
    }
  }

  static String formatDate(DateTime date) => dateFormat.format(date);

  static List<DateTime> getDatesForCurrentAndNextWeek() {
    List<DateTime> dateList = [];

    var now = DateTime.now();
    var currentDate = DateTime(now.year, now.month, now.day);

    if (currentDate.weekday != DateTime.sunday) {
      dateList.add(currentDate);
    }
    currentDate = currentDate.add(const Duration(days: 1));

    // Add days of current week
    while (currentDate.weekday != DateTime.monday) {
      if (currentDate.weekday != DateTime.sunday) {
        dateList.add(currentDate);
      }
      currentDate = currentDate.add(const Duration(days: 1));
    }

    // Add days of next week
    while (currentDate.weekday != DateTime.sunday) {
      dateList.add(currentDate);
      currentDate = currentDate.add(const Duration(days: 1));
    }

    return dateList;
  }

  static DateTime getSelectedDate() {
    var now = DateTime.now();
    var today = DateTime(now.year, now.month, now.day);

    if (today.weekday == DateTime.sunday) {
      return now.add(const Duration(days: 1));
    } else {
      return today;
    }
  }
}
