import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/helpers/notifications_helper.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/models/timetable/timetable_occurrence_screen_arguments.dart';
import 'package:oth_app/screens/timetable/timetable_screen.dart';
import 'package:oth_app/widgets/oth_delete_dialog.dart';
import 'package:oth_app/widgets/timetable/dialogs/edit_occurrence_date_dialog.dart';
import 'package:oth_app/widgets/timetable/dialogs/edit_occurrence_dialog.dart';
import 'package:oth_app/widgets/timetable/dialogs/delete_occurrence_dialog.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TimetableOccurrenceScreen extends StatefulWidget {
  static const routeName = '/timetable-occurrence-screen';

  const TimetableOccurrenceScreen({Key key}) : super(key: key);

  @override
  _TimetableOccurrenceScreenState createState() =>
      _TimetableOccurrenceScreenState();
}

class _TimetableOccurrenceScreenState extends State<TimetableOccurrenceScreen> {
  AppLocalizations _loc;

  static const LIGHTER_COLOR = Color.fromRGBO(242, 242, 242, 1);
  static const DARKER_COLOR = Color.fromRGBO(224, 224, 224, 1);
  static const TEXT_COLOR = Color.fromRGBO(115, 115, 115, 1);
  static const double COLOR_CONTAINER_WIDTH = 10;
  static const double BASIC_INFO_TILE_HEIGHT = 56;
  static const TEXT_FIELD_HEIGHT = 48.0;
  static const double BUTTON_DIAMETER = 48;
  static const double FONT_SIZE = 16;
  static const BORDER_RADIUS = 8.0;

  TimetableOccurrence _timetableOccurrence;
  Subject _subject;
  Occurrence _occurrence;
  bool _editMode = false;
  final TextEditingController _professorController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _roomController = TextEditingController();
  final TextEditingController _eventNoteController = TextEditingController();
  final TextEditingController _generalNoteController = TextEditingController();
  DateTime _newStartDate;
  DateTime _newEndDate;

  void _getRouteArguments(BuildContext context) {
    TimetableOccurrenceScreenArguments arguments =
        ModalRoute.of(context).settings.arguments;
    _timetableOccurrence = arguments.timetableOccurrence;
    _subject = arguments.subject;
    _occurrence = _subject.occurrences.firstWhere((occ) => occ
        .timetableOccurrences
        .any((ttOcc) => ttOcc.id == _timetableOccurrence.id));
    _professorController.text = _timetableOccurrence.professor;
    _dateController.text = DateHelper.getFormattedDateSpan(
      context,
      _timetableOccurrence.startTime,
      _timetableOccurrence.endTime,
    );
    _roomController.text = _timetableOccurrence.room;
    _eventNoteController.text = _timetableOccurrence.eventNote ?? "";
    _generalNoteController.text = _subject.generalNote ?? "";
  }

  String _getTitleText() {
    return _timetableOccurrence.name +
        (_timetableOccurrence.exercise
            ? ' ${_loc.timetable_occurrence_title_exercise}'
            : ' ${_loc.timetable_occurrence_title_lecture}');
  }

  InputDecoration _getInputDecoration({bool multiline = false}) {
    return InputDecoration(
      errorMaxLines: 1,
      errorText: "Null",
      errorStyle: const TextStyle(fontSize: 0, color: Colors.transparent),
      contentPadding: multiline
          ? const EdgeInsets.only(left: 5.0, top: 0.0, bottom: 8.0)
          : const EdgeInsets.only(left: 5.0, top: 0.0),
      border: InputBorder.none,
      hintStyle: const TextStyle(color: TEXT_COLOR),
    );
  }

  BoxDecoration _getBoxDecoration() {
    return const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(BORDER_RADIUS)));
  }

  void _deleteTimetableOccurrence() async {
    final result = await showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return DeleteOccurrenceDialog(
            subject: _subject,
          );
        });
    if (result == "Serie") {
      await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return OthDeleteDialog(
              title: "Serie löschen",
              contentText: "Willst du die gesamte Serie wirklich löschen?",
              onDelete: () async {
                bool last = false;
                int index = _subject.occurrences
                    .indexWhere((element) => element.id == _occurrence.id);
                //if there is only one occurrence --> subject has to be deleted
                if (_subject.occurrences.length == 1) {
                  last = true;
                }
                //set occurrence to deleted
                _subject.occurrences[index].isDeleted = true;
                //delete reminder if set
                if (_subject.occurrences[index].reminder) {
                  await flutterLocalNotificationsPlugin
                      .cancel(_subject.occurrences[index].id.hashCode);
                }
                // Remove deleted Occurrences
                _subject.occurrences = _subject.occurrences
                    .where((occ) => !(occ.isDeleted ?? false))
                    .toList();
                // delete subject if it's last occurrence
                if (last) {
                  await TimetableStore.instance.delete(_subject);
                } else {
                  await TimetableStore.instance.update(_subject);
                }
                BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
                Navigator.of(context)
                    .popUntil(ModalRoute.withName(TimetableScreen.routeName));
              },
            );
          });
    }
    // if result == "Serienelement"
    else {
      await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return OthDeleteDialog(
              title: "Serienelement löschen",
              contentText: "Willst du das Serienelement wirklich löschen?",
              onDelete: () async {
                if (_occurrence.reminder) {
                  await flutterLocalNotificationsPlugin
                      .cancel(_timetableOccurrence.id.hashCode);
                }
                _occurrence.timetableOccurrences.removeWhere(
                    (element) => element.id == _timetableOccurrence.id);
    final result = await showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return DeleteOccurrenceDialog(
            subject: _subject,
          );
        });
    if (result == "Serie") {
      await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return OthDeleteDialog(
              title: "Serie löschen",
              contentText: "Willst du die gesamte Serie wirklich löschen?",
              onDelete: () async {
                bool last = false;
                int index = _subject.occurrences
                    .indexWhere((element) => element.id == _occurrence.id);
                //if there is only one occurrence --> subject has to be deleted
                if (_subject.occurrences.length == 1) {
                  last = true;
                }
                //set occurrence to deleted
                _subject.occurrences[index].isDeleted = true;
                //delete reminder if set
                if (_subject.occurrences[index].reminder) {
                  await flutterLocalNotificationsPlugin
                      .cancel(_subject.occurrences[index].id.hashCode);
                }
                // Remove deleted Occurrences
                _subject.occurrences = _subject.occurrences
                    .where((occ) => !(occ.isDeleted ?? false))
                    .toList();
                // delete subject if it's last occurrence
                if (last) {
                  await TimetableStore.instance.delete(_subject);
                } else {
                  await TimetableStore.instance.update(_subject);
                }
                BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
                Navigator.of(context)
                    .popUntil(ModalRoute.withName(TimetableScreen.routeName));
              },
            );
          });
    }
    // if result == "Serienelement"
    else {
      await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return OthDeleteDialog(
              title: "Serienelement löschen",
              contentText: "Willst du das Serienelement wirklich löschen?",
              onDelete: () async {
                if (_occurrence.reminder) {
                  await flutterLocalNotificationsPlugin
                      .cancel(_timetableOccurrence.id.hashCode);
                }
                _occurrence.timetableOccurrences.removeWhere(
                    (element) => element.id == _timetableOccurrence.id);

                await TimetableStore.instance.update(_subject);
                BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
                Navigator.of(context)
                    .popUntil(ModalRoute.withName(TimetableScreen.routeName));
              },
            );
          });
    }
  }
                await TimetableStore.instance.update(_subject);
                BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
                Navigator.of(context)
                    .popUntil(ModalRoute.withName(TimetableScreen.routeName));
              },
            );
          });
    }
  }

  void _editTimetableOccurrence() async {
    final result = await showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return EditOccurrenceDialog(
            subject: _subject,
          );
        });

    if (result != null) {
      setState(() {
        _professorController.text = _timetableOccurrence.professor;
        _dateController.text = DateHelper.getFormattedDateSpan(
          context,
          _timetableOccurrence.startTime,
          _timetableOccurrence.endTime,
        );
        _roomController.text = _timetableOccurrence.room;
        _eventNoteController.text = _timetableOccurrence.eventNote ?? "";
        _generalNoteController.text = _subject.generalNote ?? "";
        _editMode = true;
      });
    }
  }

  void _editTimetableOccurrenceDate() async {
    final result = await showDialog<List<DateTime>>(
        context: context,
        builder: (BuildContext ctx) {
          return EditOccurrenceDateDialog(
              oldStartDate: _timetableOccurrence.startTime,
              oldEndDate: _timetableOccurrence.endTime);
        });

    if (result != null) {
      if (result.length >= 2) {
        _newStartDate = result[0];
        _newEndDate = result[1];
        _dateController.text = DateHelper.getFormattedDateSpan(
          context,
          _newStartDate,
          _newEndDate,
        );
      }
    }
  }

  void _saveTimetableOccurrence() async {
    setState(() {
      _timetableOccurrence.professor = _professorController.text;
      if (_newStartDate != null && _newEndDate != null) {
        _timetableOccurrence.startTime = _newStartDate;
        _timetableOccurrence.endTime = _newEndDate;
      }
      _timetableOccurrence.room = _roomController.text;
      _timetableOccurrence.eventNote = _eventNoteController.text;
      _subject.generalNote = _generalNoteController.text;
      _editMode = false;
    });
    await TimetableStore.instance.update(_subject);
    if (_occurrence.reminder) {
      await flutterLocalNotificationsPlugin
          .cancel(_timetableOccurrence.id.hashCode);
      await scheduleTimetableOccurrenceNotification(
          _subject, _timetableOccurrence);
    }
    BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
  }

  void _cancelEditation() {
    setState(() {
      _editMode = false;
    });
  }

  Future<bool> _onPopped() async {
    if (_editMode) {
      setState(() {
        _editMode = false;
      });
      return false;
    } else {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    if (_timetableOccurrence == null && _subject == null) {
      _getRouteArguments(context);
    }

    return Scaffold(
      appBar: _buildAppBar(),
      body: WillPopScope(
        onWillPop: _onPopped,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Stack(
              children: [
                _getTimetableOccurrenceInfos(),
                _getTitleWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      centerTitle: true,
      title: Text(_timetableOccurrence.name),
      leading: IconButton(
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.arrow_back),
        tooltip: _loc.timetable_occurrence_back_tooltip,
      ),
    );
  }

  Widget _getTimetableOccurrenceInfos() {
    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(8.0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                  spreadRadius: 2,
                )
              ]),
          child: Padding(
            padding: const EdgeInsets.only(top: 44.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 6.0,
                  color: DARKER_COLOR,
                ),
                _getBasicInfoTile(Icons.person, _timetableOccurrence.professor,
                    DARKER_COLOR, _professorController),
                InkWell(
                    onTap: _editMode ? _editTimetableOccurrenceDate : null,
                    child: IgnorePointer(
                        child: _getBasicInfoTile(
                            Icons.access_time,
                            DateHelper.getFormattedDateSpan(
                              context,
                              _timetableOccurrence.startTime,
                              _timetableOccurrence.endTime,
                            ),
                            LIGHTER_COLOR,
                            _dateController))),
                _getBasicInfoTile(Icons.location_on, _timetableOccurrence.room,
                    DARKER_COLOR, _roomController),
                _getTimetableOccurrenceNote(),
                _getGeneralNote(),
              ],
            ),
          ),
        ),
        _getEditAndDeleteButton(),
      ],
    );
  }

  Widget _getTitleWidget() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: const BorderRadius.all(Radius.circular(8))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _getColorContainer(),
          _getTitle(),
        ],
      ),
    );
  }

  Widget _getColorContainer() {
    return Container(
      width: COLOR_CONTAINER_WIDTH,
      decoration: BoxDecoration(
          border: Border.all(
              color: _subject.color, width: 5.0, style: BorderStyle.solid),
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(8.0),
          ),
          color: _subject.color),
    );
  }

  Widget _getTitle() {
    return Expanded(
        child: AutoSizeText(
      _getTitleText(),
      style: const TextStyle(
          color: Colors.white,
          fontSize: 18.0,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w500),
      maxLines: 2,
      textAlign: TextAlign.center,
    ));
  }

  Widget _getBasicInfoTile(IconData icon, String text, Color color,
      TextEditingController controller) {
    return Container(
      height: BASIC_INFO_TILE_HEIGHT,
      color: color,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 8.0, right: _editMode ? 4.0 : 8.0),
            child: Icon(icon, color: Theme.of(context).primaryColor),
          ),
          _editMode
              ? _getEditMode(controller: controller)
              : Expanded(
                  child: Text(
                  text,
                  style: const TextStyle(fontSize: FONT_SIZE),
                ))
        ],
      ),
    );
  }

  Widget _getEditMode(
      {bool multiline = false, TextEditingController controller}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(
              constraints: BoxConstraints(
                  minHeight: TEXT_FIELD_HEIGHT,
                  maxHeight: multiline ? double.infinity : TEXT_FIELD_HEIGHT),
              decoration: _getBoxDecoration(),
              child: TextFormField(
                maxLengthEnforcement: multiline
                    ? MaxLengthEnforcement.enforced
                    : MaxLengthEnforcement.none,
                maxLines: multiline ? null : 1,
                keyboardType:
                    multiline ? TextInputType.multiline : TextInputType.text,
                controller: controller,
                decoration: _getInputDecoration(multiline: multiline),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getTimetableOccurrenceNote() {
    String text = _timetableOccurrence.eventNote;
    if (_timetableOccurrence.eventNote == '' ||
        _timetableOccurrence.eventNote == null) {
      text = _loc.timetable_occurrence_note;
    }
    bool subjectHasNote =
        _subject.generalNote != null && _subject.generalNote != '';
    return Container(
      decoration: BoxDecoration(
        borderRadius: subjectHasNote
            ? BorderRadius.circular(0.0)
            : const BorderRadius.vertical(bottom: Radius.circular(8.0)),
        color: LIGHTER_COLOR,
      ),
      constraints: const BoxConstraints(minHeight: BASIC_INFO_TILE_HEIGHT),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: _editMode ? 6.0 : 12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                  left: 8.0,
                  right: _editMode ? 4.0 : 8.0,
                  top: _editMode ? 6.0 : 0.0),
              child: Icon(Icons.info, color: Theme.of(context).primaryColor),
            ),
            _editMode
                ? _getEditMode(
                    controller: _eventNoteController, multiline: true)
                : Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 6.0, top: 2.0),
                          child: Text(text,
                              style: const TextStyle(fontSize: FONT_SIZE)),
                        ),
                      ],
                    ),
                  )
          ],
        ),
      ),
    );
  }

  Widget _getGeneralNote() {
    if (_subject.generalNote != null && _subject.generalNote != "") {
      return Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(8.0)),
          color: DARKER_COLOR,
        ),
        constraints: const BoxConstraints(minHeight: BASIC_INFO_TILE_HEIGHT),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: _editMode ? 6.0 : 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(
                    left: 8.0,
                    right: _editMode ? 4.0 : 8.0,
                    top: _editMode ? 6.0 : 0.0),
                child:
                    Icon(Icons.comment, color: Theme.of(context).primaryColor),
              ),
              _editMode
                  ? _getEditMode(
                      controller: _generalNoteController, multiline: true)
                  : Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.only(right: 6.0, top: 2.0),
                            child: Text(_subject.generalNote,
                                style: const TextStyle(fontSize: FONT_SIZE)),
                          ),
                        ],
                      ),
                    )
            ],
          ),
        ),
      );
    }
    return Container();
  }

  Widget _getEditAndDeleteButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [_getDeleteButton(), _getEditButton()],
      ),
    );
  }

  Widget _getDeleteButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        height: BUTTON_DIAMETER,
        width: BUTTON_DIAMETER,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BUTTON_DIAMETER / 2),
            color: LIGHTER_COLOR),
        child: IconButton(
          onPressed:
              _editMode ? _saveTimetableOccurrence : _deleteTimetableOccurrence,
          color: LIGHTER_COLOR,
          icon: Icon(
            _editMode ? Icons.check : Icons.delete,
            color: Theme.of(context).primaryColor,
          ),
          tooltip: _loc.timetable_occurrence_delete_tooltip,
        ),
      ),
    );
  }

  Widget _getEditButton() {
    return Container(
      height: BUTTON_DIAMETER,
      width: BUTTON_DIAMETER,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(BUTTON_DIAMETER / 2),
          color: LIGHTER_COLOR),
      child: IconButton(
        onPressed: _editMode ? _cancelEditation : _editTimetableOccurrence,
        color: LIGHTER_COLOR,
        icon: Icon(_editMode ? Icons.clear : Icons.edit,
            color: Theme.of(context).primaryColor),
        tooltip: _loc.timetable_occurrence_edit_tooltip,
      ),
    );
  }
}
