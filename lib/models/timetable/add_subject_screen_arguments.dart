import 'package:oth_app/models/timetable/subject.dart';

class AddSubjectScreenArguments {
  Subject subject;
  DateTime timeSlotStartDate;

  AddSubjectScreenArguments({this.subject, this.timeSlotStartDate});

  Map<String, dynamic> toMap() => {
        "subject": subject,
        "timeSlotStartDate": timeSlotStartDate,
      };
}
