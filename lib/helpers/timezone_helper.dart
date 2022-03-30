import 'package:timezone/data/latest.dart';
import 'package:timezone/standalone.dart';

class TimezoneHelper {
  static const timezoneLocationString = 'Europe/Berlin';

  /// Converts a DateTime to a TZDateTime with using Europe/Berlin Timezone
  static TZDateTime toTZDateTime(DateTime dateTime) {
    initializeTimeZones();
    Location timezoneLocation = getLocation(timezoneLocationString);
    return TZDateTime.from(dateTime, timezoneLocation);
  }
}
