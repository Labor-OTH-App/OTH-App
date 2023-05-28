import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/data/subject_store.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/services/base_service.dart';

class SubjectRepository {
  SubjectRepository._() {
    _subjectStore = SubjectStore.instance;
  }

  static final SubjectRepository instance = SubjectRepository._();

  final BaseService _baseService = BaseService();

  SubjectStore _subjectStore;

  Future<List<Subject>> getAll() async {
    // TODO(maj36600): Await backend endpoints for URL
    final response = await _baseService.get(APIConfig.professorsPath);

    return _parseLoadedSubjects(response);
  }

  Future<Subject> getSubjectById(String id) async =>
      _subjectStore.getSubjectById(id);

  Future<List<Subject>> getSubjectsOfFaculty(String facultyId) async {
    // TODO(maj36600): Await backend endpoints for URL
    final response = await _baseService
        .get('${APIConfig.facultyPath}/$facultyId${APIConfig.subjectsPath}');

    return _parseLoadedSubjects(response);
  }

  Future<List<Subject>> _parseLoadedSubjects(Response<dynamic> response) async {
    final networkSubjects = List<dynamic>.of(response.data)
        .map((subject) => Subject.fromJson(subject))
        .toList();

    await _subjectStore.update(networkSubjects);
    return networkSubjects;
  }
}
