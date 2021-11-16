import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/helpers/notifications_helper.dart';
import 'package:oth_app/models/timetable/add_subject_screen_arguments.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/screens/timetable/add_subject_screen.dart';
import 'package:oth_app/widgets/oth_delete_dialog.dart';
import 'package:add_to_calendar/add_to_calendar.dart' as add2calendar;

class SubjectTile extends StatelessWidget {
  final Subject _subject;

  static const SUBJECT_TILE_COLOR = Color.fromRGBO(242, 242, 242, 1);
  static const SUBJECT_TILE_HEIGHT = 80.0;
  static const SUBJECT_TILE_BORDER_RADIUS = 8.0;
  static const NAME_FONT_SIZE = 18.0;
  static const PROF_FONT_SIZE = 15.0;
  static const COLOR_CONTAINER_WIDTH = 14.0;
  static const BUTTON_CONTAINER_WIDTH = 60.0;
  static const BUTTON_WIDTH = BUTTON_CONTAINER_WIDTH - 12;

  SubjectTile(this._subject);

  void _editSubject(Subject subject, BuildContext context) {
    Navigator.of(context).pushNamed(AddSubjectScreen.routeName,
        arguments: AddSubjectScreenArguments(subject: subject));
  }

  void _exportSubject(Subject subject, BuildContext context) async {
    for (Occurrence o in _subject.occurrences) {
      Repetition rep;
      int frequency;
      add2calendar.FrequencyType type;
      String exerciseOrLecture;
      o.exercise
          ? exerciseOrLecture = "Übung"
          : exerciseOrLecture = "Vorlesung";

      _subject.occurrences.forEach((element) {
        rep = element.repetition;
        if ("Repetition.weekly" == rep.toString()) {
          type = add2calendar.FrequencyType.WEEKLY;
          frequency = 1;
        } else if ("Repetition.twoWeekly" == rep.toString()) {
          type = add2calendar.FrequencyType.WEEKLY;
          frequency = 2;
        } else if ("Repetition.monthly" == rep.toString()) {
          type = add2calendar.FrequencyType.MONTHLY;
          frequency = 1;
        }

        o.timetableOccurrences.forEach((element) {
          add2calendar.AddToCalendar.addToCalendar(
            title: element.shortName,
            startTime: element.startTime,
            endTime: element.endTime,
            location: element.room,
            description: element.name +
                "\n\n" +
                exerciseOrLecture +
                "\n\n" +
                element.eventNote +
                "\n\n" +
                _subject.generalNote,
            isAllDay: false,
            frequency: frequency,
            frequencyType: type,
          );
        });
      });
    }
  }

  void _deleteSubject(Subject subject, BuildContext context) async {
    showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return OthDeleteDialog(
            title: "Fach löschen",
            contentText:
                "Willst du das Fach ${subject.name} wirklich löschen? Es werden dadurch auch alle Vorlesungen/Übungen dieses Faches gelöscht.",
            onDelete: () async {
              for (Occurrence o in _subject.occurrences) {
                if (o.reminder) {
                  for (TimetableOccurrence ttOcc in o.timetableOccurrences) {
                    await flutterLocalNotificationsPlugin
                        .cancel(ttOcc.id.hashCode);
                  }
                }
              }
              await TimetableStore.instance.delete(subject);
              BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
              Navigator.of(context).pop();
            },
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _editSubject(_subject, context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Container(
          height: SUBJECT_TILE_HEIGHT,
          decoration: BoxDecoration(
              color: SUBJECT_TILE_COLOR,
              borderRadius: const BorderRadius.all(
                  Radius.circular(SUBJECT_TILE_BORDER_RADIUS)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                  spreadRadius: 0,
                )
              ]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: COLOR_CONTAINER_WIDTH,
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: _subject.color,
                          width: COLOR_CONTAINER_WIDTH / 2,
                          style: BorderStyle.solid),
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(SUBJECT_TILE_BORDER_RADIUS),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      width: MediaQuery.of(context).size.width -
                          COLOR_CONTAINER_WIDTH -
                          BUTTON_CONTAINER_WIDTH -
                          BUTTON_CONTAINER_WIDTH -
                          48.0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AutoSizeText(
                            _subject.name,
                            style: TextStyle(fontSize: NAME_FONT_SIZE),
                            maxLines: 2,
                            minFontSize: 16,
                            overflow: TextOverflow.ellipsis,
                          ),
                          AutoSizeText(_subject.professor,
                              style: TextStyle(fontSize: PROF_FONT_SIZE),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              InkWell(
                onTap: () => _exportSubject(_subject, context),
                child: Container(
                  width: BUTTON_CONTAINER_WIDTH,
                  child: Center(
                    child: Container(
                        height: BUTTON_WIDTH,
                        width: BUTTON_WIDTH,
                        decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(
                                Radius.circular(BUTTON_WIDTH / 2)),
                            color: Colors.white),
                        child: Center(
                            child: Icon(
                              Icons.download_rounded,
                              color: Theme.of(context).primaryColor,
                              semanticLabel: "Fach exportieren",
                            ))),
                  ),
                ),
              ),
              InkWell(
                onTap: () => _deleteSubject(_subject, context),
                child: Container(
                  width: BUTTON_CONTAINER_WIDTH,
                  child: Center(
                    child: Container(
                        height: BUTTON_WIDTH,
                        width: BUTTON_WIDTH,
                        decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(
                                Radius.circular(BUTTON_WIDTH / 2)),
                            color: Colors.white),
                        child: Center(
                            child: Icon(
                          Icons.delete,
                          color: Theme.of(context).primaryColor,
                          semanticLabel: "Fach löschen",
                        ))),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
