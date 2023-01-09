library date_helper;

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/models/timetable/occurrence.dart';

enum Day { monday, tuesday, wednesday, thursday, friday, saturday, sunday }

/// Returns localized month name by index (0-11)
String getLocalizedMonthName(BuildContext context, int index) {
  final AppLocalizations loc = AppLocalizations.of(context);

  final months = {
    1: loc.january,
    2: loc.february,
    3: loc.march,
    4: loc.april,
    5: loc.may,
    6: loc.june,
    7: loc.july,
    8: loc.august,
    9: loc.september,
    10: loc.october,
    11: loc.november,
    12: loc.december,
  };

  return months[index] ?? months[0];
}

/// Returns days map (internal method)
Map<int, String> _getDaysMap(BuildContext context) {
  final AppLocalizations loc = AppLocalizations.of(context);

  return {
    0: loc.monday,
    1: loc.tuesday,
    2: loc.wednesday,
    3: loc.thursday,
    4: loc.friday,
    5: loc.saturday,
    6: loc.sunday
  };
}

/// Returns index by localized weekday
int getIndexByLocalizedString(
  BuildContext context,
  String localizedDay,
) {
  final days = _getDaysMap(context);

  return days.keys.firstWhere(
      (i) => days.entries.elementAt(i).value == localizedDay,
      orElse: () => 0);
}

/// Returns localized weekday by index (0-6)
String getLocalizedWeekdayByIndex(BuildContext context, int index) {
  final days = _getDaysMap(context);

  return days[index] ?? days[0];
}

/// Returns localized weekday by Day (enum)
String getLocalizedWeekdayByDay(BuildContext context, Day day) {
  final AppLocalizations loc = AppLocalizations.of(context);

  final days = {
    Day.monday: loc.monday,
    Day.tuesday: loc.tuesday,
    Day.wednesday: loc.wednesday,
    Day.thursday: loc.thursday,
    Day.friday: loc.friday,
    Day.saturday: loc.saturday,
    Day.sunday: loc.sunday
  };

  return days[day] ?? days[0];
}

/// Returns repetition map (internal method)
Map<int, String> _getRepetitionMap(BuildContext context) {
  final AppLocalizations loc = AppLocalizations.of(context);

  return {
    0: loc.repetition_one_time,
    1: loc.repetition_weekly,
    2: loc.repetition_two_weekly,
    3: loc.repetition_four_weekly,
  };
}

/// Returns index by localized repetition
int getIndexByLocalizedRepetition(
  BuildContext context,
  String localizedRepetition,
) {
  final repetition = _getRepetitionMap(context);

  return repetition.keys.firstWhere(
      (i) => repetition.entries.elementAt(i).value == localizedRepetition,
      orElse: () => 1);
}

/// Returns localized repetition intervals (0-3)
String getLocalizedRepetitionIntervalsByIndex(BuildContext context, int index) {
  final repetitions = _getRepetitionMap(context);

  return repetitions[index] ?? repetitions[1];
}

/// Returns localized repetition intervals by Repetition (enum)
String getLocalizedRepetitionIntervalsByRepetition(
    BuildContext context, Repetition rep) {
  final AppLocalizations loc = AppLocalizations.of(context);

  final repetitions = {
    Repetition.once: loc.repetition_one_time,
    Repetition.weekly: loc.repetition_weekly,
    Repetition.twoWeekly: loc.repetition_two_weekly,
    Repetition.fourWeekly: loc.repetition_four_weekly,
  };

  return repetitions[rep] ?? repetitions[1];
}

String getFormattedDateString(BuildContext context, Event event) {
  final AppLocalizations loc = AppLocalizations.of(context);

  if (event.endTime.difference(event.startTime).inDays <= 1) {
    return '${DateFormat.yMMMEd('de_DE').format(event.startTime)}\n${event.isAllDay ? loc.all_day : '${DateFormat.jm("de_DE").format(event.startTime).toString()} - ${DateFormat.jm("de_DE").format(event.endTime).toString()} Uhr'}';
  } else {
    return '${DateFormat.yMMMEd('de_DE').format(event.startTime)} - ${DateFormat.yMMMEd("de_DE").format(event.endTime).toString()}\n${event.isAllDay ? loc.all_day : '${DateFormat.jm("de_DE").format(event.startTime).toString()} '
        '- ${DateFormat.jm("de_DE").format(event.endTime).toString()} Uhr'}';
  }
}

String getFormattedHourString(BuildContext context, Event event) {
  final AppLocalizations loc = AppLocalizations.of(context);

  return event.isAllDay
      ? loc.all_day
      : '${DateFormat.jm("de_DE").format(event.startTime).toString()} - ${DateFormat.jm("de_DE").format(event.endTime).toString()} ${loc.o_clock}';
}

String getFormattedDateSpan(
    BuildContext context, DateTime startTime, DateTime endTime) {
  final AppLocalizations loc = AppLocalizations.of(context);

  return '${DateFormat.yMMMEd('de_DE').format(startTime)}, ${DateFormat.jm("de_DE").format(startTime).toString()} - ${DateFormat.jm("de_DE").format(endTime).toString()} ${loc.o_clock}';
}
