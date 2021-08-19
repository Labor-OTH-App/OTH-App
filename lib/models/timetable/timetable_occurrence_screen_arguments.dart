import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';

class TimetableOccurrenceScreenArguments {
  Subject subject;
  TimetableOccurrence timetableOccurrence;

  TimetableOccurrenceScreenArguments(this.subject, this.timetableOccurrence);

  TimetableOccurrenceScreenArguments.fromJson(Map<String, dynamic> data) {
    this.subject = Subject.fromJson(data["subject"]);
    this.timetableOccurrence =
        TimetableOccurrence.fromJson(data["timetableOccurrence"]);
  }

  Map<String, dynamic> toMap() => {
        "subject": subject.toMap(),
        "timetableOccurrence": timetableOccurrence.toMap(),
      };
}
