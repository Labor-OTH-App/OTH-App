import 'package:intl/date_symbol_data_file.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/mensaplan/canteen.dart';
import 'package:oth_app/models/mensaplan/opening_date.dart';


class CanteenHelper {
  static const nonAllergens = [
    "Geflügel", "Schweinefleisch", "Rindfleisch", "Lamm", "Wild", "Fisch",
    "Alkohol", "Mensa Vital", "Aktionsgericht", "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen",
    "vegetarisch", "vegan",
  ];

  // An allergen will be printed below the title of the meal. For a non allergen an icon is existing and will be printed next to the meal.
  static bool isAllergen(String allergen) => !nonAllergens.contains(allergen);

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

  static String formatAllergens(Set<String> allergens) {
    var formattedAllergens = "";
    for (var allergen in allergens) {
      if (isAllergen(allergen)) {
        if (formattedAllergens.isNotEmpty) {
          formattedAllergens = formattedAllergens + ", ";
        }
        formattedAllergens = formattedAllergens + allergen;
      }
    }
    return formattedAllergens;
  }

  static String formatFoodPrice(double studentPrice) {
    var price = studentPrice.toString();
    if (studentPrice == 0) {
      return "n.a.";
    } else {
      return price + "0€";
    }
  }

  static String formatDate(String dateString) {
    DateTime dateTime = DateTime.parse(dateString);
    initializeDateFormatting("de", null);
    var dateformat = new DateFormat.EEEE("de").add_MMMd();
    return dateformat.format(dateTime);
  }

  static OpeningDate getFirstDateOrNull(Canteen selectedCanteen) {
    List<OpeningDate> dates = selectedCanteen.dates;
    if (dates.isNotEmpty) {
      return dates.first;
    } else {
      return null;
    }
  }

  static List<OpeningDate> getDatesForCurrentAndNextWeek() {
    List<DateTime> dateList = [];
    DateTime currentDate = DateTime.now();
    if (currentDate.weekday != DateTime.sunday) {
      dateList.add(currentDate);
    }
    currentDate = currentDate.add(Duration(days: 1));

    // Add days of current week
    while (currentDate.weekday != DateTime.monday) {
      if (currentDate.weekday != DateTime.sunday) {
        dateList.add(currentDate);
      }
      currentDate = currentDate.add(Duration(days: 1));
    }

    // Add days of next week
    while (currentDate.weekday != DateTime.sunday) {
      dateList.add(currentDate);
      currentDate = currentDate.add(Duration(days: 1));
    }

    return dateList
        .map((dateTime) => new DateFormat("yyyy-MM-dd", null).format(dateTime))
        .map((formattedDate) => new OpeningDate(formattedDate, false))
        .toList();
  }

  static int getIndexOfOpeningDate(Canteen canteen, OpeningDate date) {
    var dateStrings = canteen.dates.map((openingDate) => openingDate.date).toList();
    return dateStrings.indexOf(date.date);
  }
}
