import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/timetable/lecture.dart';
import 'package:oth_app/services/base_service.dart';

class LectureService {
  final BaseService _baseService = BaseService();

  Future<List<Lecture>> getLecturesOfFaculty(String facultyId) async {
    final response = await _baseService
        .get('${APIConfig.facultyPath}/$facultyId${APIConfig.lecturesPath}');

    final List rawLectures = List.from(response.data);

    final List<Lecture> lectures =
        rawLectures.map((lecture) => Lecture.fromJson(lecture)).toList();

    return lectures;
  }
}
