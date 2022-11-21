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
import 'dialogs/export_subject_dialog.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SubjectTile extends StatelessWidget {
  final Subject subject;

  static const SUBJECT_TILE_COLOR = Color.fromRGBO(242, 242, 242, 1);
  static const SUBJECT_TILE_HEIGHT = 80.0;
  static const SUBJECT_TILE_BORDER_RADIUS = 8.0;
  static const NAME_FONT_SIZE = 18.0;
  static const PROF_FONT_SIZE = 15.0;
  static const COLOR_CONTAINER_WIDTH = 14.0;
  static const BUTTON_CONTAINER_WIDTH = 60.0;
  static const BUTTON_WIDTH = BUTTON_CONTAINER_WIDTH - 12;

  const SubjectTile({Key key, this.subject}) : super(key: key);

  void _editSubject(Subject selectedSubject, BuildContext context) {
    Navigator.of(context).pushNamed(AddSubjectScreen.routeName,
        arguments: AddSubjectScreenArguments(subject: selectedSubject));
  }

  void _deleteSubject(Subject selectedSubject, BuildContext context,
      AppLocalizations loc) async {
    showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return OthDeleteDialog(
            title: loc.timetable_subject_tile_dialog_title,
            contentText: '${loc.timetable_subject_tile_dialog_content_1} '
                '${selectedSubject.name} ${loc.timetable_subject_tile_dialog_content_2}',
            onDelete: () async {
              for (Occurrence o in subject.occurrences) {
                if (o.reminder) {
                  for (TimetableOccurrence ttOcc in o.timetableOccurrences) {
                    await flutterLocalNotificationsPlugin
                        .cancel(ttOcc.id.hashCode);
                  }
                }
              }
              await TimetableStore.instance.delete(selectedSubject);
              BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
              Navigator.of(context).pop();
            },
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return InkWell(
      onTap: () => _editSubject(subject, context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Container(
          height: SUBJECT_TILE_HEIGHT,
          decoration: const BoxDecoration(
              color: SUBJECT_TILE_COLOR,
              borderRadius:
                  BorderRadius.all(Radius.circular(SUBJECT_TILE_BORDER_RADIUS)),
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
                          color: subject.color,
                          width: COLOR_CONTAINER_WIDTH / 2,
                          style: BorderStyle.solid),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(SUBJECT_TILE_BORDER_RADIUS),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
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
                            subject.name,
                            style: const TextStyle(fontSize: NAME_FONT_SIZE),
                            maxLines: 2,
                            minFontSize: 16,
                            overflow: TextOverflow.ellipsis,
                          ),
                          AutoSizeText(subject.professor,
                              style: const TextStyle(fontSize: PROF_FONT_SIZE),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              InkWell(
                onTap: () => showExportDialog(subject, context),
                child: SizedBox(
                  width: BUTTON_CONTAINER_WIDTH,
                  child: Center(
                    child: Container(
                        height: BUTTON_WIDTH,
                        width: BUTTON_WIDTH,
                        decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(
                                Radius.circular(BUTTON_WIDTH / 2)),
                            color: Colors.white),
                        child: Center(
                            child: Icon(
                          Icons.download_rounded,
                          color: Theme.of(context).primaryColor,
                          semanticLabel:
                              loc.timetable_subject_tile_export_subject,
                        ))),
                  ),
                ),
              ),
              InkWell(
                onTap: () => _deleteSubject(subject, context, loc),
                child: SizedBox(
                  width: BUTTON_CONTAINER_WIDTH,
                  child: Center(
                    child: Container(
                        height: BUTTON_WIDTH,
                        width: BUTTON_WIDTH,
                        decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(
                                Radius.circular(BUTTON_WIDTH / 2)),
                            color: Colors.white),
                        child: Center(
                            child: Icon(
                          Icons.delete,
                          color: Theme.of(context).primaryColor,
                          semanticLabel:
                              loc.timetable_subject_tile_delete_subject,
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

  void showExportDialog(Subject subject, BuildContext context) async {
    await showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return ExportSubjectDialog(subject: subject);
        });
  }
}
