import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_event.dart';
import 'package:oth_app/blocs/lecture/lecture_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/lecture_store.dart';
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
        List<Lecture> lectures = await _lectureStore.getAll();
        if (lectures.isNotEmpty) yield LectureLoaded(lectures);
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
      try {
        List<Faculty> faculties = await _facultyStore.getAll();
        List<Lecture> lectures = [];
        for (Faculty f in faculties) {
          if (f.selectedInFeed) {
            lectures.addAll(
                await _lectureService.getLecturesOfFaculty(f.identifier));
          }
        }
        await _lectureStore.update(lectures);
        if (lectures.isNotEmpty) {
          yield LectureLoading();
          yield LectureLoaded(lectures);
        }
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    } else if (event is UpdateLecture) {
      try {
        List<Faculty> faculties = await _facultyStore.getAll();
        List<Lecture> lectures = [];
        for (Faculty f in faculties) {
          if (f.selectedInFeed) {
            lectures.addAll(
                await _lectureService.getLecturesOfFaculty(f.identifier));
          }
        }
        await _lectureStore.update(lectures);
        if (lectures.isNotEmpty) {
          yield LectureLoading();
          yield LectureLoaded(lectures);
        }
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
  }
}
