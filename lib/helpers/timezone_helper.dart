import 'package:timezone/data/latest.dart';
import 'package:timezone/standalone.dart';

class TimezoneHelper {
  static const timezoneLocationString = 'Europe/Berlin';

  /// Converts a DateTime ta a TZDateTime with using Europe/Berlin Timezone
  static TZDateTime toTZDateTime(DateTime dateTime) {
    initializeTimeZones();
    Location timezoneLocation = getLocation('Europe/Berlin');
    return TZDateTime.from(dateTime, timezoneLocation);
  }
}
