library timezone_helper;

import 'package:timezone/data/latest.dart';
import 'package:timezone/standalone.dart';

const timezoneLocationString = 'Europe/Berlin';

/// Converts a DateTime to a TZDateTime with using Europe/Berlin Timezone
TZDateTime toTZDateTime(DateTime dateTime) {
  initializeTimeZones();
  final Location timezoneLocation = getLocation(timezoneLocationString);
  return TZDateTime.from(dateTime, timezoneLocation);
}
