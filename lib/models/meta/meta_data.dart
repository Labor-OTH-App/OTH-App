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

  MetaData(this.metaLectures, this.holidays, this.semesterPeriods, this.buildingLetters, this.equipments);

  MetaData.fromJson(Map<String, dynamic> data){
    this.metaLectures = (data["lectures"] as List).map((lecture) => MetaLecture.fromJson(lecture));
    this.holidays = (data["holidays"] as List).map((holiday) => Holiday.fromJson(holiday));
    this.semesterPeriods = (data["semesterPeriods"] as List).map((semesterPeriod) => SemesterPeriod.fromJson(semesterPeriod));

    var roomFinderFilterData = data["roomFinderFilter"];
    this.buildingLetters = roomFinderFilterData["buildings"];
    this.equipments = (roomFinderFilterData["equipment"] as List).map((equipment) => Equipment.fromJson(equipment));
  }
}