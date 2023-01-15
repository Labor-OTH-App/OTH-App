import 'package:oth_app/models/meta/holiday.dart';
import 'package:oth_app/models/meta/semester_period.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';

class MetaData {
  List<Holiday> holidays;
  List<SemesterPeriod> semesterPeriods;
  List<String> buildingLetters;
  List<Equipment> equipments;
  List<String> roomTypes;

  MetaData(
    this.holidays,
    this.semesterPeriods,
    this.buildingLetters,
    this.equipments,
    this.roomTypes,
  );

  MetaData.fromJson(Map<String, dynamic> data) {
    holidays = List<dynamic>.of(data['holidays'])
        .map<Holiday>((holiday) => Holiday.fromJson(holiday))
        .toList();
    semesterPeriods = List<dynamic>.of(data['semesterPeriods'])
        .map<SemesterPeriod>(
          (semesterPeriod) => SemesterPeriod.fromJson(semesterPeriod),
        )
        .toList();

    final roomFinderFilterData =
        Map<String, dynamic>.from(data['roomFinderFilter']);

    buildingLetters = List<String>.from(roomFinderFilterData['buildings']);
    equipments = List<dynamic>.of(roomFinderFilterData['equipment'])
        .map<Equipment>((equipment) => Equipment.fromJson(equipment))
        .toList();
    roomTypes = List<String>.from(roomFinderFilterData['roomTypes']);
  }
}
