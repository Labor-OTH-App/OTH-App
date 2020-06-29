import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
import 'package:oth_app/services/base_service.dart';

class FacultyService {
  BaseService _baseService = BaseService();

  Future<List<Room>> getAllFaculties({int requestCount : 0}) async {
    try {
      final res = await _baseService.get(APIConfig.FACULTY_PATH, requestCount: requestCount);
      final data = res.data;

      assert(data is List);


      List<Room> faculties = [];
      for (var v in res.data) {
        Room faculty = Room.fromJson(v);
        faculties.add(faculty);
      }

      return faculties;
    } catch (error) {
      return Future.error(error);
    }
  }

  Future<Room> getFacultyById(String id, {int requestCount : 0}) async {
    try {
      String path = APIConfig.FACULTY_PATH + "/" + id;
      final res = await _baseService.get(path, requestCount: requestCount);
      final data = res.data;

      return Room.fromJson(data);
    } catch (error) {
      return Future.error(error);
    }
  }

}
