import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:uuid/uuid.dart';

class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {

  TimetableStore _timetableStore;

  TimetableBloc() {
    _timetableStore = TimetableStore.instance;
  }

  @override
  TimetableState get initialState => TimetableUninitialized();

  @override
  Stream<TimetableState> mapEventToState(TimetableEvent event) async* {
    if(event is InitTimetable) {
      yield TimetableLoading();
      try {
        List<Subject> subjects = await _timetableStore.getAll();
        if (subjects.length > 0) {
          yield TimetableLoaded(subjects);
        }
      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
    if(event is UpdateTimetable) {
      try {
        List<Subject> subjects = await _timetableStore.getAll();
        yield TimetableLoading();
        yield TimetableLoaded(subjects);

      } catch (error, stacktrace) {
        print(error);
        print(stacktrace);
      }
    }
    if(event is MockTimetableData) {
      Subject s = Subject(id: Uuid().v1(), color: Colors.blue, shortName: "RT", professor: "Prof. Watzke", name: "Rechnertechnik");
      List<Occurrence> occurrences = [
        Occurrence(id: Uuid().v1(), room: "K013", exercise: false, repetition: Repetition.weekly, startTime: DateTime(2020, 07, 06, 13, 30), endTime: DateTime(2020, 07, 06, 15)),
        Occurrence(id: Uuid().v1(), room: "K016", exercise: true, repetition: Repetition.weekly, startTime: DateTime(2020, 07, 08, 10), endTime: DateTime(2020, 07, 08, 11, 30)),
      ];
      for(Occurrence o in occurrences) {
        switch(o.repetition) {
          case Repetition.once:
            o.timetableOccurrences = [TimetableOccurrence(
                id: Uuid().v1(),
                room: o.room,
                name: s.name,
                shortName: s.shortName,
                exercise: o.exercise,
                professor: s.professor,
                startTime: o.startTime,
                endTime: o.endTime)];
            break;
          case Repetition.weekly:
            o.timetableOccurrences = List.generate(20, (index) {
              return TimetableOccurrence(
                  id: Uuid().v1(),
                  room: o.room,
                  name: s.name,
                  shortName: s.shortName,
                  exercise: o.exercise,
                  professor: s.professor,
                  startTime: o.startTime.add(Duration(days: index * 7)),
                  endTime: o.endTime.add(Duration(days: index * 7)));
            });
            break;
          case Repetition.twoWeekly:
            o.timetableOccurrences = List.generate(20, (index) {
              return TimetableOccurrence(
                  id: Uuid().v1(),
                  room: o.room,
                  name: s.name,
                  shortName: s.shortName,
                  exercise: o.exercise,
                  professor: s.professor,
                  startTime: o.startTime.add(Duration(days: index * 14)),
                  endTime: o.endTime.add(Duration(days: index * 14)));
            });
            break;
          case Repetition.monthly:
            o.timetableOccurrences = List.generate(20, (index) {
              return TimetableOccurrence(
                  id: Uuid().v1(),
                  room: o.room,
                  name: s.name,
                  shortName: s.shortName,
                  exercise: o.exercise,
                  professor: s.professor,
                  startTime: o.startTime.add(Duration(days: index * 28)),
                  endTime: o.endTime.add(Duration(days: index * 28)));
            });
            break;
        }
      }
      s.occurrences = occurrences;
      yield TimetableLoading();
      yield TimetableLoaded([s]);
    }
  }
}