import 'package:oth_app/models/meta/holiday.dart';
import 'package:oth_app/models/meta/semester_period.dart';

class MetaData {
  List<Holiday> holidays;
  List<SemesterPeriod> semesterPeriods;

  MetaData(this.holidays, this.semesterPeriods);

  MetaData.fromJson(Map<String, dynamic> data) {
    holidays = List<dynamic>.of(data['holidays'])
        .map<Holiday>((holiday) => Holiday.fromJson(holiday))
        .toList();
    semesterPeriods = List<dynamic>.of(data['semesterPeriods'])
        .map<SemesterPeriod>(
          (semesterPeriod) => SemesterPeriod.fromJson(semesterPeriod),
        )
        .toList();
  }
}
