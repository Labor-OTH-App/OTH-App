import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/services/base_service.dart';

class FacultyService {
  final BaseService _baseService = BaseService();

  Future<List<Faculty>> getAllFaculties({int requestCount = 0}) async {
    try {
      final res = await _baseService.get(
        APIConfig.facultyPath,
        requestCount: requestCount,
      );
      final data = res.data;

      assert(data is List, 'The response data must be a list');

      final List<Faculty> faculties = [];
      for (final v in res.data) {
        final Faculty faculty = Faculty.fromJson(v);
        faculties.add(faculty);
      }

      return faculties;
    } on Exception catch (error) {
      return Future.error(error);
    }
  }

  Future<Faculty> getFacultyById(String id, {int requestCount = 0}) async {
    try {
      final String path = '${APIConfig.facultyPath}/$id';
      final res = await _baseService.get(path, requestCount: requestCount);
      final data = res.data;

      return Faculty.fromJson(data);
    } on Exception catch (error) {
      return Future.error(error);
    }
  }
}
