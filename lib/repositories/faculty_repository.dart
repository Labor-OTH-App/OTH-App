import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/services/faculty_service.dart';

class FacultyRepository {
  FacultyStore _facultyStore;
  FacultyService _facultyService;

  FacultyRepository._() {
    _facultyStore = FacultyStore.instance;
    _facultyService = FacultyService();
  }

  static final FacultyRepository instance = FacultyRepository._();

  Future<List<Faculty>> getAll() async {
    final List<Faculty> networkFaculties =
        await _facultyService.getAllFaculties();

    await _facultyStore.update(networkFaculties, saveFeedSelection: true);
    return networkFaculties;
  }

  Future<Faculty> getFacultyById(String id) async =>
      _facultyService.getFacultyById(id);
}
