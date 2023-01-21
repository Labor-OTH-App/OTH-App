import 'package:oth_app/models/timetable/subject.dart';

class AddSubjectScreenArguments {
  AddSubjectScreenArguments({this.subject, this.timeSlotStartDate});

  Subject subject;
  DateTime timeSlotStartDate;

  Map<String, dynamic> toMap() => {
        'subject': subject,
        'timeSlotStartDate': timeSlotStartDate,
      };
}
