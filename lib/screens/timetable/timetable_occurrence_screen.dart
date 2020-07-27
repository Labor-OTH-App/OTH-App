import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';

class TimetableOccurrenceScreen extends StatefulWidget {
  static const routeName = '/timetable-occurrence-screen';

  @override
  _TimetableOccurrenceScreenState createState() => _TimetableOccurrenceScreenState();
}

class _TimetableOccurrenceScreenState extends State<TimetableOccurrenceScreen> {

  static const LIGHTER_COLOR = Color.fromRGBO(242, 242, 242, 1);
  static const DARKER_COLOR = Color.fromRGBO(224, 224, 224, 1);
  static const double COLOR_CONTAINER_WIDTH = 10;
  static const double BASIC_INFO_TILE_HEIGHT = 50;
  static const double BUTTON_DIAMETER = 50;

  TimetableOccurrence _timetableOccurrence;
  Subject _subject;

  void _getRouteArguments(BuildContext context) {
    Map<String, dynamic> arguments = ModalRoute.of(context).settings.arguments;
    _timetableOccurrence = arguments["timetableOccurrence"];
    _subject = arguments["subject"];
  }

  String _getTitleText() {
    return _timetableOccurrence.name + (_timetableOccurrence.exercise ? " Übung" : " Vorlesung");
  }

  void _deleteTimetableOccurrence() {

  }

  void _editTimetableOccurrence() {

  }

  @override
  Widget build(BuildContext context) {
    _getRouteArguments(context);

    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(
          children: [
            _getTimetableOccurrenceInfos(),
            _getTitleWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      centerTitle: true,
      title: Text(_timetableOccurrence.name),
    );
  }

  Widget _getTimetableOccurrenceInfos() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(8.0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                  spreadRadius: 2,
                )
              ]
          ),
          child: Padding(
            padding: const EdgeInsets.only(top: 44.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 6.0,
                  color: DARKER_COLOR,
                ),
                _getBasicInfoTile(Icons.person, _timetableOccurrence.professor, DARKER_COLOR),
                _getBasicInfoTile(Icons.access_time, DateHelper.getFormattedDateSpan(_timetableOccurrence.startTime, _timetableOccurrence.endTime), LIGHTER_COLOR),
                _getBasicInfoTile(Icons.location_on, _timetableOccurrence.room, DARKER_COLOR),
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
          borderRadius: const BorderRadius.all(Radius.circular(8))
      ),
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
              color: _subject.color,
              width: 5.0,
              style: BorderStyle.solid
          ),
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(8.0),
          ),
          color: _subject.color
      ),
    );
  }

  Widget _getTitle() {
    return Expanded(
        child: AutoSizeText(
          _getTitleText(),
          style: TextStyle(
              color: Colors.white,
              fontSize: 18.0,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w500
          ),
          maxLines: 2,
          textAlign: TextAlign.center,
        )
    );
  }

  Widget _getBasicInfoTile(IconData icon, String text, Color color) {
    return Container(
      height: BASIC_INFO_TILE_HEIGHT,
      color: color,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Icon(icon, color: Theme.of(context).primaryColor),
          ),
          Text(text)
        ],
      ),
    );
  }

  Widget _getTimetableOccurrenceNote() {
    String text = _timetableOccurrence.eventNote;
    if(_timetableOccurrence.eventNote == "" || _timetableOccurrence.eventNote == null)
      text = "Hier kannst du eine Einzelnotiz für diese Veranstaltung hinzufügen.";
    bool subjectHasNote = _subject.generalNote != null && _subject.generalNote != "";
    return Container(
      decoration: BoxDecoration(
        borderRadius: subjectHasNote ? BorderRadius.circular(0.0) : const BorderRadius.vertical(bottom: Radius.circular(8.0)),
        color: LIGHTER_COLOR,
      ),
      constraints: BoxConstraints(
          minHeight: BASIC_INFO_TILE_HEIGHT
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Icon(Icons.info, color: Theme.of(context).primaryColor),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _getGeneralNote() {
    if(_subject.generalNote != null && _subject.generalNote != "")
      return Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8.0)),
          color: DARKER_COLOR,
        ),
        constraints: BoxConstraints(
          minHeight: BASIC_INFO_TILE_HEIGHT
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Icon(Icons.comment, color: Theme.of(context).primaryColor),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_subject.generalNote),
                  ],
                ),
              )
            ],
          ),
        ),
      );
    return Container();
  }

  Widget _getEditAndDeleteButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _getDeleteButton(),
          _getEditButton()
        ],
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
            color: LIGHTER_COLOR
        ),
        child: IconButton(
          onPressed: _deleteTimetableOccurrence,
          color: LIGHTER_COLOR,
          icon: Icon(Icons.delete, color: Theme.of(context).primaryColor),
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
          color: LIGHTER_COLOR
      ),
      child: IconButton(
        onPressed: _editTimetableOccurrence,
        color: LIGHTER_COLOR,
        icon: Icon(Icons.edit, color: Theme.of(context).primaryColor),
      ),
    );
  }
}
