import 'package:oth_app/models/meta/holiday.dart';
import 'package:oth_app/models/meta/semester_period.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';

class MetaData {

  MetaData(this.holidays, this.semesterPeriods, this.buildingLetters,
      this.equipments, this.roomTypes);

  MetaData.fromJson(Map<String, dynamic> data) {
    holidays = data['holidays']
        .map<Holiday>((holiday) => Holiday.fromJson(holiday))
        .toList();
    semesterPeriods = data['semesterPeriods']
        .map<SemesterPeriod>(
            (semesterPeriod) => SemesterPeriod.fromJson(semesterPeriod))
        .toList();

    final roomFinderFilterData = data['roomFinderFilter'];
    buildingLetters = roomFinderFilterData['buildings'].cast<String>();
    equipments = roomFinderFilterData['equipment']
        .map<Equipment>((equipment) => Equipment.fromJson(equipment))
        .toList();
    roomTypes = roomFinderFilterData['roomTypes'].cast<String>();
  }
  List<Holiday> holidays;
  List<SemesterPeriod> semesterPeriods;
  List<String> buildingLetters;
  List<Equipment> equipments;
  List<String> roomTypes;
}
