import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';

class TimetableOccurrenceScreenArguments {

  TimetableOccurrenceScreenArguments(this.subject, this.timetableOccurrence);

  TimetableOccurrenceScreenArguments.fromJson(Map<String, dynamic> data) {
    subject = Subject.fromJson(data['subject']);
    timetableOccurrence =
        TimetableOccurrence.fromJson(data['timetableOccurrence']);
  }
  Subject subject;
  TimetableOccurrence timetableOccurrence;

  Map<String, dynamic> toMap() => {
        'subject': subject.toMap(),
        'timetableOccurrence': timetableOccurrence.toMap(),
      };
}
