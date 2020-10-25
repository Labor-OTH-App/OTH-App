import 'package:intl/intl.dart';
import 'package:oth_app/models/mensaplan/canteen.dart';
import 'package:oth_app/models/mensaplan/opening_date.dart';


class CanteenHelper {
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

  static bool arePositionsEqual(Canteen canteen, OpeningDate date, int position) {
    return getIndexOfOpeningDate(canteen, date) == position;
  }

  static int getIndexOfOpeningDate(Canteen canteen, OpeningDate date) {
    var dateStrings = canteen.dates.map((openingDate) => openingDate.date).toList();
    return dateStrings.indexOf(date.date);
  }
}
