import 'package:intl/intl.dart';
import 'package:oth_app/models/calendar/event.dart';

class DateHelper {
  static String getFormattedDateString(Event event) {
    if (event.endTime.difference(event.startTime).inDays <= 1) {
      return DateFormat.yMMMEd("de_DE").format(event.startTime).toString() +
          '\n' +
          (event.isAllDay
              ? 'ganztägig'
              : '${DateFormat.jm("de_DE").format(event.startTime).toString()} - ${DateFormat.jm("de_DE").format(event.endTime).toString()} Uhr');
    } else {
      return DateFormat.yMMMEd("de_DE").format(event.startTime).toString() +
          ' - ${DateFormat.yMMMEd("de_DE").format(event.endTime).toString()}' +
          '\n' +
          (event.isAllDay
              ? 'ganztägig'
              : '${DateFormat.jm("de_DE").format(event.startTime).toString()} '
                  '- ${DateFormat.jm("de_DE").format(event.endTime).toString()} Uhr');
    }
  }

  static String getFormattedHourString(Event event) {
    return event.isAllDay
        ? 'ganztägig'
        : '${DateFormat.jm("de_DE").format(event.startTime).toString()} - ${DateFormat.jm("de_DE").format(event.endTime).toString()} Uhr';
  }

  static String getFormattedDateSpan(DateTime startTime, DateTime endTime) {
    return DateFormat.yMMMEd("de_DE").format(startTime).toString() +
        ', ' +
        '${DateFormat.jm("de_DE").format(startTime).toString()} - ${DateFormat.jm("de_DE").format(endTime).toString()} Uhr';
  }
}
