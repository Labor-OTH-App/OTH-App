import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CanteenHelper {
  static Map<String, String> getNonAllergens(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return {
      "Schweinefleisch": loc.non_allergens_pork,
      "Rindfleisch": loc.non_allergens_beef,
      "Geflügel": loc.non_allergens_poultry,
      "Lamm": loc.non_allergens_lamb,
      "Wild": loc.non_allergens_wild,
      "Fisch": loc.non_allergens_fish,
      "Alkohol": loc.non_allergens_alcohol,
      "Mensa Vital": loc.non_allergens_mensa_vital,
      "Aktionsgericht": loc.non_allergens_special_dish,
      "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen":
          loc.non_allergens_bio,
      "vegetarisch": loc.non_allergens_vegetarian,
      "vegan": loc.non_allergens_vegan,
    };
  }

  static Map<String, String> getLabelingIngredients(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return {
      loc.ingredients_dye: "1",
      loc.ingredients_preservative: "2",
      loc.ingredients_antioxidant: "3",
      loc.ingredients_flavor_enhancer: "4",
      loc.ingredients_sulphurated: "5",
      loc.ingredients_blackened: "6",
      loc.ingredients_waxed: "7",
      loc.ingredients_phosphate: "8",
      loc.ingredients_sweetener_saccharin: "9",
      loc.ingredients_sweetener_aspartam: "10",
      loc.ingredients_sweetener_cyclamat: "11",
      loc.ingredients_sweetener_acesulfam: "12",
      loc.ingredients_quinine: "13",
      loc.ingredients_caffeinated: "14",
      loc.ingredients_genetically_modified: "15",
      loc.ingredients_contains_sulfites: "16",
      loc.ingredients_contains_phenylalanine: "17"
    };
  }

  static Map<String, String> getLabelingAllergens(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return {
      loc.allergens_gluten: "A",
      loc.allergens_wheat: "AA",
      loc.allergens_rye: "AB",
      loc.allergens_barley: "AC",
      loc.allergens_oats: "AD",
      loc.allergens_spelt: "AE",
      loc.allergens_kamut: "AF",
      loc.allergens_crustaceans: "B",
      loc.allergens_eggs: "C",
      loc.allergens_fish: "D",
      loc.allergens_peanuts: "E",
      loc.allergens_soy: "F",
      loc.allergens_milk: "G",
      loc.allergens_nuts: "H",
      loc.allergens_almond: "HA",
      loc.allergens_hazelnut: "HB",
      loc.allergens_walnut: "HC",
      loc.allergens_cashew: "HD",
      loc.allergens_pecan: "HE",
      loc.allergens_brazil_nut: "HF",
      loc.allergens_pistachio: "HG",
      loc.allergens_macadamia_nut: "HH",
      loc.allergens_queensland_nut: "HI",
      loc.allergens_celery: "I",
      loc.allergens_mustard: "J",
      loc.allergens_sesame_seeds: "K",
      loc.allergens_sulfur_dioxide_and_sulfites: "L",
      loc.allergens_lupines: "M",
      loc.allergens_molluscs: "N",
      loc.allergens_nitrate: "O",
      loc.allergens_nitrite_curing_salt: "P"
    };
  }

  static DateFormat getDateFormat(AppLocalizations loc) =>
      DateFormat.EEEE(loc.localeName).add_MMMd();

  //static final dateFormat = DateFormat.EEEE().add_MMMd();

  // An allergen will be printed below the title of the meal. For a non allergen an icon is existing and will be printed next to the meal.
  static bool isAllergen(BuildContext context, String allergen) =>
      !getNonAllergens(context).containsKey(allergen);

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

  static String formatIngredients(
      BuildContext context, List<String> ingredients) {
    var ingredientLabels = Set<String>();
    for (var ingredient in ingredients) {
      String ingredientLabel = getLabelingIngredients(context)[ingredient] ??
          getLabelingAllergens(context)[ingredient];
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

  static String formatDate(AppLocalizations loc, DateTime date) =>
      getDateFormat(loc).format(date);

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
