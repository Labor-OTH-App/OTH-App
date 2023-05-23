import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/faculty/faculty_event.dart';
import 'package:oth_app/blocs/faculty/faculty_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/lecture_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/services/lecture_service.dart';

class FacultyBloc extends Bloc<FacultyEvent, FacultyState> {
  FacultyBloc(Config appConfig) : super(FacultyUninitialized()) {
    _lectureStore = LectureStore.instance;
    _lectureService = LectureService();
    _facultyStore = FacultyStore.instance;
    _config = appConfig;

    on<FacultyEvent>(_mapLectureEventToState);
  }

  LectureStore _lectureStore;
  LectureService _lectureService;
  FacultyStore _facultyStore;
  Config _config;

  Future<void> _mapLectureEventToState(
    FacultyEvent event,
    Emitter<FacultyState> emit,
  ) async {
    if (event is InitFaculty) {
      emit(FacultyLoading());
      try {
        final faculty = (await _facultyStore.getAll()).firstWhere(
          (f) => f.identifier == _config.selectedFaculty,
          orElse: () => Faculty(),
        );

        if (faculty.identifier != null && faculty.identifier.isNotEmpty) {
          final lectures = await _lectureService.getLecturesOfFaculty(
            faculty.identifier,
          );

          await _lectureStore.update(lectures);

          if (lectures.isNotEmpty) {
            emit(FacultyLoading());
            emit(FacultyLoaded(lectures));
          }
        }
      } on Exception catch (error, stacktrace) {
        if (event is InitFaculty) {
          AppLogger.e('Error while loading lectures.', error, stacktrace);
        } else if (event is UpdateFaculty) {
          AppLogger.e('Error while updating lectures.', error, stacktrace);
        }
      }
    }
  }
}
