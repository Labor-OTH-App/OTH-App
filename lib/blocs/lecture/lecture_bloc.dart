import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_event.dart';
import 'package:oth_app/blocs/lecture/lecture_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/lecture_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/services/lecture_service.dart';

class LectureBloc extends Bloc<LectureEvent, LectureState> {
  LectureBloc(Config appConfig) {
    _lectureStore = LectureStore.instance;
    _lectureService = LectureService();
    _facultyStore = FacultyStore.instance;
    _config = appConfig;
  }

  LectureStore _lectureStore;
  LectureService _lectureService;
  FacultyStore _facultyStore;
  Config _config;

  @override
  LectureState get initialState => LectureUninitialized();

  @override
  Stream<LectureState> mapEventToState(LectureEvent event) async* {
    if (event is InitLecture || event is UpdateLecture) {
      if (event is InitLecture) {
        yield LectureLoading();
      }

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
            yield LectureLoading();
            yield LectureLoaded(lectures);
          }
        }
      } on Exception catch (error, stacktrace) {
        if (event is InitLecture) {
          AppLogger.e('Error while loading lectures.', error, stacktrace);
        } else if (event is UpdateLecture) {
          AppLogger.e('Error while updating lectures.', error, stacktrace);
        }
      }
    }
  }
}
