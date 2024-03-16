import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/data/semester_store.dart';
import 'package:oth_app/models/meta/semester.dart';
import 'package:oth_app/services/base_service.dart';

class SemesterRepository {
  SemesterRepository._() {
    _semesterStore = SemesterStore.instance;
  }

  static final SemesterRepository instance = SemesterRepository._();

  final BaseService _baseService = BaseService();

  SemesterStore _semesterStore;

  Future<Semester> getSemesterById(String id) async =>
      _semesterStore.getSemesterById(id);

  Future<List<Semester>> getSemesterOfFaculty(String facultyId) async {
    final response = await _baseService
        .get('${APIConfig.facultyPath}/$facultyId${APIConfig.semestersPath}');

    return _parseLoadedSubjects(response);
  }

  Future<List<Semester>> _parseLoadedSubjects(
    Response<dynamic> response,
  ) async {
    final networkSubjects = List<dynamic>.of(response.data)
        .map((semester) => Semester.fromJson(semester))
        .toList();

    await _semesterStore.update(networkSubjects);
    return networkSubjects;
  }
}
