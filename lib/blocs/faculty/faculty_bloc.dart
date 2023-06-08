import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/faculty/faculty_event.dart';
import 'package:oth_app/blocs/faculty/faculty_state.dart';
import 'package:oth_app/data/lecture_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/repositories/faculty_repository.dart';
import 'package:oth_app/repositories/professor_repository.dart';
import 'package:oth_app/repositories/subject_repository.dart';
import 'package:oth_app/services/lecture_service.dart';

class FacultyBloc extends Bloc<FacultyEvent, FacultyState> {
  FacultyBloc(Config appConfig) : super(FacultyUninitialized()) {
    _lectureStore = LectureStore.instance;
    _lectureService = LectureService();
    _config = appConfig;

    _facultyRepository = FacultyRepository.instance;
    _professorRepository = ProfessorRepository.instance;
    _subjectRepository = SubjectRepository.instance;

    on<FacultyEvent>(_mapLectureEventToState);
  }

  LectureStore _lectureStore;
  LectureService _lectureService;
  Config _config;

  FacultyRepository _facultyRepository;
  ProfessorRepository _professorRepository;
  SubjectRepository _subjectRepository;

  Future<void> _mapLectureEventToState(
    FacultyEvent event,
    Emitter<FacultyState> emit,
  ) async {
    if (event is InitFaculty || event is UpdateFaculty) {
      emit(FacultyLoading());
      try {
        // Load faculties
        final faculties = await _facultyRepository.getAll();

        // Determine selected faculty
        final faculty = faculties.firstWhere(
          (f) => f.identifier == _config.selectedFaculty,
          orElse: () => Faculty(),
        );

        if (faculty.identifier != null && faculty.identifier.isNotEmpty) {
          // Load professors
          final professors = await _professorRepository.getProfessorsOfFaculty(
            faculty.identifier,
          );

          // Load subjects
          final subjects =
              await _subjectRepository.getSubjectsOfFaculty(faculty.identifier);

          // Load Lectures
          // TODO(maj36600): Rework into repository
          final lectures = await _lectureService.getLecturesOfFaculty(
            faculty.identifier,
          );

          await _lectureStore.update(lectures);

          emit(FacultyLoaded(faculties, professors, subjects, lectures));
        }
      } on Exception catch (error, stacktrace) {
        if (event is InitFaculty) {
          AppLogger.e('Error while loading faculties.', error, stacktrace);
        } else if (event is UpdateFaculty) {
          AppLogger.e('Error while updating faculties.', error, stacktrace);
        }
        emit(FacultyLoadingError());
      }
    }
  }
}
