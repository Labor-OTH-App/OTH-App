import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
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

import 'package:oth_app/widgets/timetable/dialogs/export_subject_dialog.dart';

class SubjectTile extends StatefulWidget {
  final Subject subject;

  static const subjectTileColor = Color.fromRGBO(242, 242, 242, 1);
  static const subjectTileHeight = 80.0;
  static const subjectTileBorderRadius = 8.0;
  static const nameFontSize = 18.0;
  static const profFontSize = 15.0;
  static const colorContainerWidth = 14.0;
  static const buttonContainerWidth = 60.0;
  static const buttonWidth = buttonContainerWidth - 12;

  const SubjectTile({Key key, this.subject}) : super(key: key);

  @override
  State<SubjectTile> createState() => _SubjectTileState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Subject>('subject', subject));
  }
}

class _SubjectTileState extends State<SubjectTile> {
  Future<void> _editSubject(
    Subject selectedSubject,
    BuildContext context,
  ) async =>
      Navigator.of(context).pushNamed(
        AddSubjectScreen.routeName,
        arguments: AddSubjectScreenArguments(subject: selectedSubject),
      );

  Future<void> _deleteSubject(
    Subject selectedSubject,
    BuildContext context,
    AppLocalizations loc,
  ) async =>
      showDialog(
        context: context,
        builder: (ctx) => OthDeleteDialog(
          title: loc.timetable_subject_tile_dialog_title,
          contentText: '${loc.timetable_subject_tile_dialog_content_1} '
              '${selectedSubject.name} '
              '${loc.timetable_subject_tile_dialog_content_2}',
          onDelete: () async {
            for (final Occurrence o in widget.subject.occurrences) {
              if (o.reminder) {
                for (final TimetableOccurrence ttOcc
                    in o.timetableOccurrences) {
                  await flutterLocalNotificationsPlugin
                      .cancel(ttOcc.id.hashCode);
                }
              }
            }
            await TimetableStore.instance.delete(selectedSubject);

            if (!mounted) {
              return;
            }
            BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
            Navigator.of(context).pop();
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return InkWell(
      onTap: () async => _editSubject(widget.subject, context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Container(
          height: SubjectTile.subjectTileHeight,
          decoration: const BoxDecoration(
            color: SubjectTile.subjectTileColor,
            borderRadius: BorderRadius.all(
              Radius.circular(SubjectTile.subjectTileBorderRadius),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 2,
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: SubjectTile.colorContainerWidth,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: widget.subject.color,
                        width: SubjectTile.colorContainerWidth / 2,
                      ),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(
                          SubjectTile.subjectTileBorderRadius,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width -
                          SubjectTile.colorContainerWidth -
                          SubjectTile.buttonContainerWidth -
                          SubjectTile.buttonContainerWidth -
                          48.0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AutoSizeText(
                            widget.subject.name,
                            style: const TextStyle(
                              fontSize: SubjectTile.nameFontSize,
                            ),
                            maxLines: 2,
                            minFontSize: 16,
                            overflow: TextOverflow.ellipsis,
                          ),
                          AutoSizeText(
                            widget.subject.professor,
                            style: const TextStyle(
                              fontSize: SubjectTile.profFontSize,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              InkWell(
                onTap: () async => showExportDialog(widget.subject, context),
                child: SizedBox(
                  width: SubjectTile.buttonContainerWidth,
                  child: Center(
                    child: Container(
                      height: SubjectTile.buttonWidth,
                      width: SubjectTile.buttonWidth,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(
                          Radius.circular(SubjectTile.buttonWidth / 2),
                        ),
                        color: Colors.white,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.download_rounded,
                          color: Theme.of(context).primaryColor,
                          semanticLabel:
                              loc.timetable_subject_tile_export_subject,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: () async => _deleteSubject(widget.subject, context, loc),
                child: SizedBox(
                  width: SubjectTile.buttonContainerWidth,
                  child: Center(
                    child: Container(
                      height: SubjectTile.buttonWidth,
                      width: SubjectTile.buttonWidth,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(
                          Radius.circular(SubjectTile.buttonWidth / 2),
                        ),
                        color: Colors.white,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.delete,
                          color: Theme.of(context).primaryColor,
                          semanticLabel:
                              loc.timetable_subject_tile_delete_subject,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> showExportDialog(Subject subject, BuildContext context) async =>
      showDialog(
        context: context,
        builder: (ctx) => ExportSubjectDialog(subject: subject),
      );
}
