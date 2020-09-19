import 'package:oth_app/models/meta/holiday.dart';
import 'package:oth_app/models/meta/meta_lecture.dart';
import 'package:oth_app/models/meta/semester_period.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';


class MetaData {
  List<MetaLecture> metaLectures;
  List<Holiday> holidays;
  List<SemesterPeriod> semesterPeriods;
  List<String> buildingLetters;
  List<Equipment> equipments;
  List<String> roomTypes;

  MetaData(this.metaLectures, this.holidays, this.semesterPeriods, this.buildingLetters, this.equipments, this.roomTypes);

  MetaData.fromJson(Map<String, dynamic> data){
    this.metaLectures = data["lectures"].map<MetaLecture>((lecture) => MetaLecture.fromJson(lecture)).toList();
    this.holidays = data["holidays"].map<Holiday>((holiday) => Holiday.fromJson(holiday)).toList();
    this.semesterPeriods = data["semesterPeriods"].map<SemesterPeriod>((semesterPeriod) => SemesterPeriod.fromJson(semesterPeriod)).toList();

    var roomFinderFilterData = data["roomFinderFilter"];
    this.buildingLetters = roomFinderFilterData["buildings"].cast<String>();
    this.equipments = roomFinderFilterData["equipment"].map<Equipment>((equipment) => Equipment.fromJson(equipment)).toList();
    this.roomTypes = roomFinderFilterData["roomTypes"].cast<String>();
    print("");
  }
}