library export_helper;

import 'package:device_calendar/device_calendar.dart';
import 'package:oth_app/helpers/timezone_helper.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';

RecurrenceRule getRecurrenceRule(Occurrence occurrence) {
  final Repetition rep = occurrence.repetition;
  if ('Repetition.weekly' == rep.toString()) {
    return RecurrenceRule(
      RecurrenceFrequency.Weekly,
      endDate: occurrence.timetableOccurrences.last.endTime,
    );
  } else if ('Repetition.twoWeekly' == rep.toString()) {
    return RecurrenceRule(
      RecurrenceFrequency.Weekly,
      interval: 2,
      endDate: occurrence.timetableOccurrences.last.endTime,
    );
  }
  return RecurrenceRule(
    RecurrenceFrequency.Weekly,
    interval: 4,
    endDate: occurrence.timetableOccurrences.last.endTime,
  );
}

Event createEvent(Subject subject, Occurrence occurrence, String calendarId) {
  String exerciseOrLecture;
  occurrence.exercise
      ? exerciseOrLecture = 'Übung'
      : exerciseOrLecture = 'Vorlesung';
  final Repetition rep = occurrence.repetition;
  final event = Event(calendarId);
  event.title = subject.shortName;
  event.start = toTZDateTime(occurrence.startTime);
  event.end = toTZDateTime(occurrence.endTime);
  if (occurrence.reminder) {
    final List<Reminder> reminder = [Reminder(minutes: 15)];
    event.reminders = reminder;
  }
  event.location = occurrence.room;
  if (rep != Repetition.once && rep != null) {
    event.recurrenceRule = getRecurrenceRule(occurrence);
  }
  event.description =
      '${subject.name}\n\n$exerciseOrLecture\n\n${subject.generalNote}';
  return event;
}
