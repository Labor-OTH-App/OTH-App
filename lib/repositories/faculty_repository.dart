import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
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
    List<Faculty> networkFaculties = await _facultyService.getAllFaculties();

    await _facultyStore.update(networkFaculties, saveFeedSelection: true);
    return networkFaculties;
  }

  Future<Faculty> getFaculty(String id) async {
    Faculty faculty = await _facultyService.getFacultyById(id);
    return faculty;
  }
}
