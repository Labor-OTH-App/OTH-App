import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';

class TimetableOccurrenceScreenArguments {
  TimetableOccurrenceScreenArguments({
    this.subject,
    this.timetableOccurrence,
  });

  factory TimetableOccurrenceScreenArguments.fromJson(
          Map<String, dynamic> data) =>
      TimetableOccurrenceScreenArguments(
        subject: Subject.fromJson(data['subject']),
        timetableOccurrence:
            TimetableOccurrence.fromJson(data['timetableOccurrence']),
      );

  final Subject subject;
  final TimetableOccurrence timetableOccurrence;

  Map<String, dynamic> toMap() => {
        'subject': subject.toMap(),
        'timetableOccurrence': timetableOccurrence.toMap(),
      };
}
