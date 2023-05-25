import 'package:oth_app/models/timetable/subject.dart';

class AddSubjectScreenArguments {
  AddSubjectScreenArguments({
    this.subject,
    this.timeSlotStartDate,
  });

  final Subject subject;
  final DateTime timeSlotStartDate;

  Map<String, dynamic> toMap() => {
        'subject': subject,
        'timeSlotStartDate': timeSlotStartDate,
      };
}
