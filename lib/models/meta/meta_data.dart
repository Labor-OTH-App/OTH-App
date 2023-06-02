import 'package:oth_app/models/meta/holiday.dart';
import 'package:oth_app/models/meta/semester_period.dart';

class MetaData {
  MetaData({
    this.holidays,
    this.semesterPeriods,
  });

  factory MetaData.fromJson(Map<String, dynamic> data) => MetaData(
        holidays: List<dynamic>.of(data['holidays'])
            .map<Holiday>((holiday) => Holiday.fromJson(holiday))
            .toList(),
        semesterPeriods: List<dynamic>.of(data['semesterPeriods'])
            .map<SemesterPeriod>(
              (semesterPeriod) => SemesterPeriod.fromJson(semesterPeriod),
            )
            .toList(),
      );

  final List<Holiday> holidays;
  final List<SemesterPeriod> semesterPeriods;
}
