import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_event.dart';
import 'package:oth_app/blocs/lecture/lecture_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/lecture_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/timetable/lecture.dart';
import 'package:oth_app/services/lecture_service.dart';

class LectureBloc extends Bloc<LectureEvent, LectureState> {
  LectureBloc() : super(LectureUninitialized()) {
    _lectureStore = LectureStore.instance;
    _lectureService = LectureService();
    _facultyStore = FacultyStore.instance;

    on<InitLecture>(_mapInitLectureToState);
    on<UpdateLecture>(_mapUpdateLectureToState);
  }

  LectureStore _lectureStore;
  LectureService _lectureService;
  FacultyStore _facultyStore;

  Future<void> _mapInitLectureToState(
    InitLecture event,
    Emitter<LectureState> emit,
  ) async {
    emit(LectureLoading());
    try {
      var lectures = await _lectureStore.getAll();

      final faculties = await _facultyStore.getAll();
      lectures = <Lecture>[];
      for (final faculty in faculties) {
        if (faculty.selectedInFeed) {
          lectures.addAll(
            await _lectureService.getLecturesOfFaculty(faculty.identifier),
          );
        }
      }
      await _lectureStore.update(lectures);

      emit(LectureLoaded(lectures));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading lectures.', error, stacktrace);
      emit(LectureLoadingError());
    }
  }

  Future<void> _mapUpdateLectureToState(
    UpdateLecture event,
    Emitter<LectureState> emit,
  ) async {
    emit(LectureLoading());
    try {
      final faculties = await _facultyStore.getAll();
      final lectures = <Lecture>[];
      for (final faculty in faculties) {
        if (faculty.selectedInFeed) {
          lectures.addAll(
            await _lectureService.getLecturesOfFaculty(faculty.identifier),
          );
        }
      }
      await _lectureStore.update(lectures);

      emit(LectureLoaded(lectures));
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while updating lectures.', error, stacktrace);
      emit(LectureLoadingError());
    }
  }
}
