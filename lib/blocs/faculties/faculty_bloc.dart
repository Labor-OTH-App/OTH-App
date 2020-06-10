import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oth_app/blocs/faculties/faculty_event.dart';
import 'package:oth_app/blocs/faculties/faculty_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/models/faculty.dart';
import 'package:oth_app/repositories/faculty_repository.dart';

class FacultyBloc extends Bloc<FacultyEvent, FacultyState> {

  FacultyRepository _facultyRepository;
  FacultyStore _facultyStore;

  FacultyBloc() {
    _facultyRepository = FacultyRepository.instance;
    _facultyStore = FacultyStore.instance;
  }

  @override
  FacultyState get initialState => FacultyUninitialized();

  @override
  Stream<FacultyState> mapEventToState(FacultyEvent event) async* {
    if (event is InitFaculties) {
      yield FacultiesLoading();
      try {
        List<Faculty> faculties = await _facultyStore.getAll();
        if(faculties.length > 0)
          yield FacultiesLoaded(faculties);
      } catch (error) {
        print(error);
      }
      try {
        List<Faculty> faculties = await _facultyRepository.getAll();
        yield FacultiesLoading();
        yield FacultiesLoaded(faculties);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    } else if (event is UpdateFaculties) {
      try {
        List<Faculty> faculties = await _facultyStore.getAll();
        yield FacultiesLoading();
        yield FacultiesLoaded(faculties);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
  }
}