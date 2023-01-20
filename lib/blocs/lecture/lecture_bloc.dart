import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_event.dart';
import 'package:oth_app/blocs/lecture/lecture_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/lecture_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/timetable/lecture.dart';
import 'package:oth_app/services/lecture_service.dart';

class LectureBloc extends Bloc<LectureEvent, LectureState> {
  LectureStore _lectureStore;
  LectureService _lectureService;
  FacultyStore _facultyStore;

  LectureBloc() {
    _lectureStore = LectureStore.instance;
    _lectureService = LectureService();
    _facultyStore = FacultyStore.instance;
  }

  @override
  LectureState get initialState => LectureUninitialized();

  @override
  Stream<LectureState> mapEventToState(LectureEvent event) async* {
    if (event is InitLecture) {
      yield LectureLoading();
      try {
        final List<Lecture> lectures = await _lectureStore.getAll();
        if (lectures.isNotEmpty) {
          yield LectureLoaded(lectures);
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e(
          'Error while loading lectures from store.',
          error,
          stacktrace,
        );
      }
      try {
        final List<Faculty> faculties = await _facultyStore.getAll();
        final List<Lecture> lectures = [];
        for (final Faculty f in faculties) {
          if (f.selectedInFeed) {
            lectures.addAll(
              await _lectureService.getLecturesOfFaculty(f.identifier),
            );
          }
        }
        await _lectureStore.update(lectures);
        if (lectures.isNotEmpty) {
          yield LectureLoading();
          yield LectureLoaded(lectures);
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while loading lectures.', error, stacktrace);
      }
    } else if (event is UpdateLecture) {
      try {
        final List<Faculty> faculties = await _facultyStore.getAll();
        final List<Lecture> lectures = [];
        for (final Faculty f in faculties) {
          if (f.selectedInFeed) {
            lectures.addAll(
              await _lectureService.getLecturesOfFaculty(f.identifier),
            );
          }
        }
        await _lectureStore.update(lectures);
        if (lectures.isNotEmpty) {
          yield LectureLoading();
          yield LectureLoaded(lectures);
        }
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while updating lectures.', error, stacktrace);
      }
    }
  }
}
