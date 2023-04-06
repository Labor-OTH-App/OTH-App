import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import "package:oth_app/helpers/calendar/date_helper.dart";

/// Returns weekday index from date
int getWeekDayIndexFromDate(BuildContext context, DateTime date) {
  String weekDay = DateFormat('EEEE').format(date).toLowerCase();
  int weekDayIndex = 0;

  Day.values.forEach((day) {
    if (day.name.compareTo(weekDay) == 0) weekDayIndex = day.index;
  });
  return weekDayIndex;
}
