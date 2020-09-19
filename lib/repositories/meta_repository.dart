import 'package:oth_app/models/meta/holiday.dart';
import 'package:oth_app/models/meta/meta_data.dart';
import 'package:oth_app/models/meta/meta_lecture.dart';
import 'package:oth_app/models/meta/semester_period.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/services/meta_service.dart';


class MetaDataRepository {
  MetaDataService _metaDataService;

  MetaDataRepository._() {
    _metaDataService = MetaDataService();
  }

  static final MetaDataRepository instance = MetaDataRepository._();

  Future<MetaData> getMetaData() async {
    // Todo: Fetch actual data from the university/info endpoint

    // Dummy data for testing purposes
    var lectures = [MetaLecture(1, "test", "test")];
    var holidays = [Holiday("Karfreitag", "Karfreitag", DateTime(2020, 4, 10), DateTime(2020, 4, 10))];
    var semesterPeriods = [SemesterPeriod("SoSe 2020", DateTime(2020, 03, 18), DateTime(2020, 09, 30))];
    var buildingLetters = ["A", "B", "K"];
    var equipments = [Equipment(1, "A3 Drucker Schwarz/Weiß", "4ct for page")];

    return MetaData(lectures, holidays, semesterPeriods, buildingLetters, equipments);
  }
}