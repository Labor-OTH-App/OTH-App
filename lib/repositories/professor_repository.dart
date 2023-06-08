import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/data/professor_store.dart';
import 'package:oth_app/models/meta/professor.dart';
import 'package:oth_app/services/base_service.dart';

class ProfessorRepository {
  ProfessorRepository._() {
    _professorStore = ProfessorStore.instance;
  }

  static final ProfessorRepository instance = ProfessorRepository._();

  final BaseService _baseService = BaseService();

  ProfessorStore _professorStore;

  Future<List<Professor>> getAll() async {
    // TODO(maj36600): Await backend endpoints for URL
    final response = await _baseService.get(APIConfig.professorsPath);

    return _parseLoadedProfessors(response);
  }

  Future<Professor> getProfessorById(String id) async =>
      _professorStore.getProfessorById(id);

  Future<List<Professor>> getProfessorsOfFaculty(String facultyId) async {
    // TODO(maj36600): Await backend endpoints for URL
    final response = await _baseService
        .get('${APIConfig.facultyPath}/$facultyId${APIConfig.professorsPath}');

    return _parseLoadedProfessors(response);
  }

  Future<List<Professor>> _parseLoadedProfessors(
    Response<dynamic> response,
  ) async {
    final networkProfessors = List<dynamic>.of(response.data)
        .map((professor) => Professor.fromJson(professor))
        .toList();

    await _professorStore.update(networkProfessors);
    return networkProfessors;
  }
}
