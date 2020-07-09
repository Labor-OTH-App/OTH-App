import 'package:datetime_picker_formfield/datetime_picker_formfield.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/widgets/timetable/day_selection_dialog.dart';
import 'package:oth_app/widgets/timetable/repetition_selection_dialog.dart';

class OccurrenceForm extends StatefulWidget {

  final Occurrence occurrence;
  final Function(int) onDelete;
  final GlobalKey<FormState> formKey;
  final int index;

  OccurrenceForm({this.occurrence, this.onDelete, this.formKey, this.index});

  @override
  _OccurrenceFormState createState() => _OccurrenceFormState();
}

class _OccurrenceFormState extends State<OccurrenceForm> {

  static const DAYS = ["Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag"];
  static const REPETITION = ["einmalig", "wöchentlich", "zwei-wöchentlich", "monatlich"];
  static const BACKGROUND_COLOR = Color.fromRGBO(189, 189, 189, 1);
  static const TEXT_COLOR = Color.fromRGBO(130, 130, 130, 1);
  static const DROPDOWN_COLOR = Color.fromRGBO(51, 51, 51, 1);
  static const BORDER_RADIUS = 8.0;
  static const TEXT_FIELD_HEIGHT = 38.0;
  static const DROPDOWN_ICON_SIZE = 34.0;

  Occurrence _occurrence;
  TextEditingController _dayController;
  TextEditingController _repetitionController;
  bool _exerciseValue;
  bool _occurrenceDeleted = false;

  @override
  void initState() {
    super.initState();
    _occurrence = widget.occurrence;
    _dayController = TextEditingController(text: _newOccurrence() ? null : DAYS[_occurrence.startTime.weekday - 1]);
    _repetitionController = TextEditingController(text: _newOccurrence() ? null : REPETITION[RepetitionEnumMap[_occurrence.repetition]]);
    _exerciseValue = _newOccurrence() ? false : _occurrence.exercise;
  }

  InputDecoration _getInputDecoration(String hintText, {bool dropdown = false}) {
    return InputDecoration(
      hintText: hintText,
      contentPadding: const EdgeInsets.only(left: 4.0, top: 10, bottom: 12.0),
      border: InputBorder.none,
      hintStyle: TextStyle(color: TEXT_COLOR),
      suffixIcon: dropdown ? Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Icon(Icons.keyboard_arrow_down, size: DROPDOWN_ICON_SIZE, color: DROPDOWN_COLOR,),
      ) : null,
    );
  }

  BoxDecoration _getBoxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: const BorderRadius.all(Radius.circular(BORDER_RADIUS))
    );
  }

  bool _newOccurrence() {
    return widget.occurrence.room == null;
  }

  String _validateDay(String day) {
    if(day == null || day == "") {
      return "Du musst den Tag der Veranstaltung angeben.";
    }
    return null;
  }

  void _saveDay(String day) {
    int weekday = DAYS.indexWhere((d) => d == day) + 1;
    DateTime now = DateTime.now();
    if(now.weekday - weekday < 0) {
      _occurrence.startTime =
          now.add(Duration(days: (now.weekday - weekday).abs()));
      _occurrence.endTime =
          now.add(Duration(days: 7 - (now.weekday - weekday)));
    } else {
      _occurrence.startTime =
          now.add(Duration(days: 7 - (now.weekday - weekday)));
      _occurrence.endTime =
          now.add(Duration(days: 7 - (now.weekday - weekday)));
    }
  }

  String _validateStartTime(DateTime startTime) {
    if(startTime == null || startTime.isBefore(DateTime(startTime.year, startTime.month, startTime.day, 8, 15)) || startTime.isAfter(DateTime(startTime.year, startTime.month, startTime.day, 18, 45))) {
      return "Du musst eine reguläre Startzeit angeben.";
    }
    return null;
  }

  void _saveStartTime(DateTime startTime) {
    DateTime savedStartTime = _occurrence.startTime;
    _occurrence.startTime = DateTime(savedStartTime.year, savedStartTime.month, savedStartTime.day, startTime.hour, startTime.minute);
  }

  String _validateEndTime(DateTime endTime) {
    if(endTime == null || endTime.isBefore(DateTime(endTime.year, endTime.month, endTime.day, 9, 45)) || endTime.isAfter(DateTime(endTime.year, endTime.month, endTime.day, 20, 15))) {
      return "Du musst einen reguläre Endzeitpunkt angeben.";
    }
    return null;
  }

  void _saveEndTime(DateTime endTime) {
    DateTime savedEndTime = _occurrence.endTime;
    _occurrence.endTime = DateTime(savedEndTime.year, savedEndTime.month, savedEndTime.day, endTime.hour, endTime.minute);
  }

  String _validateRoom(String room) {
    if(room == null || room == "") {
      return "Du musst den Raum der Veranstaltung angeben.";
    }
    return null;
  }

  void _saveRoom(String room) {
    _occurrence.room = room;
  }

  String _validateRepetition(String repetition) {
    if(repetition == null || repetition == "") {
      return "Du musst den Namen der Veranstaltung angeben.";
    }
    return null;
  }

  void _saveRepetition(String repetition) {
    int rep = REPETITION.indexWhere((r) => r == repetition);
    _occurrence.repetition = Occurrence.enumDecode(RepetitionEnumMap, rep);
    _occurrence.exercise = _exerciseValue;
  }

  void _openDaySelectionDialog(int selectedWeekday) async {
    FocusScope.of(context).requestFocus(new FocusNode());

    await Future.delayed(Duration(milliseconds: 80), () async {
      final result = await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return DaySelectionDialog(selectedWeekday: selectedWeekday,);
          }
      );
      if(result != null)
        _dayController.text = DAYS[result];
    });
  }

  void _openRepetitionSelectionDialog(int selectedRepetition) async {
    FocusScope.of(context).requestFocus(new FocusNode());

    await Future.delayed(Duration(milliseconds: 80), () async {
      final result = await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return RepetitionSelectionDialog(selectedRepetition: selectedRepetition,);
          }
      );
      if(result != null)
        _repetitionController.text = REPETITION[result];
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      crossFadeState: _occurrenceDeleted ? CrossFadeState.showFirst : CrossFadeState.showSecond,
      duration: Duration(milliseconds: 300),
      firstChild: Container(),
      secondChild: Stack(
          children: [
            Form(
              key: widget.formKey,
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Column(
                  children: [
                    SizedBox(height: 16.0,),
                    Container(
                      decoration: BoxDecoration(
                          color: BACKGROUND_COLOR,
                          borderRadius: const BorderRadius.all(Radius.circular(BORDER_RADIUS)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 2,
                              spreadRadius: 0,
                            )
                          ]
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 4.0, top: 4.0, bottom: 4.0),
                              child: Text("Vorkommen", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  InkWell(
                                    onTap: () => _openDaySelectionDialog(DAYS.indexWhere((day) => day == _dayController.text) == -1 ? 0 : DAYS.indexWhere((day) => day == _dayController.text)),
                                    child: IgnorePointer(
                                      child: Container(
                                        width: (MediaQuery.of(context).size.width - 48) / 2,
                                        height: TEXT_FIELD_HEIGHT,
                                        decoration: _getBoxDecoration(),
                                        child: TextFormField(
                                          decoration: _getInputDecoration("Tag", dropdown: true),
                                          controller: _dayController,
                                          validator: _validateDay,
                                          onSaved: _saveDay,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: (MediaQuery.of(context).size.width - 48) / 2,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text("VL", style: TextStyle(fontWeight: _exerciseValue ? FontWeight.normal : FontWeight.bold),),
                                        Switch(
                                          activeTrackColor: Colors.white,
                                          inactiveTrackColor: Colors.white,
                                          activeColor: Theme.of(context).primaryColor,
                                          inactiveThumbColor: Theme.of(context).primaryColor,
                                          value: _exerciseValue,
                                          onChanged: (newValue) {
                                            setState(() {
                                              _exerciseValue = newValue;
                                            });
                                          },
                                        ),
                                        Text("ÜB", style: TextStyle(fontWeight: _exerciseValue ? FontWeight.bold : FontWeight.normal),),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 5.0, bottom: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                      width: (MediaQuery.of(context).size.width - 62) / 3,
                                      height: TEXT_FIELD_HEIGHT,
                                      decoration: _getBoxDecoration(),
                                      child: _getTimeField("Beginn", _newOccurrence() ? null : _occurrence.startTime)
                                  ),
                                  Container(
                                      width: (MediaQuery.of(context).size.width - 62) / 3,
                                      height: TEXT_FIELD_HEIGHT,
                                      decoration: _getBoxDecoration(),
                                      child: _getTimeField("Ende", _newOccurrence() ? null : _occurrence.endTime)
                                  ),
                                  Container(
                                    width: (MediaQuery.of(context).size.width - 62) / 3,
                                    height: TEXT_FIELD_HEIGHT,
                                    decoration: _getBoxDecoration(),
                                    child: TextFormField(
                                      decoration: _getInputDecoration("Raum"),
                                      initialValue: _newOccurrence() ? null : _occurrence.room,
                                      validator: _validateRoom,
                                      onSaved: _saveRoom,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () => _openRepetitionSelectionDialog(REPETITION.indexWhere((repetition) => repetition == _repetitionController.text) == -1 ? 1 : REPETITION.indexWhere((repetition) => repetition == _repetitionController.text)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                child: IgnorePointer(
                                  child: Container(
                                    height: TEXT_FIELD_HEIGHT,
                                    decoration: _getBoxDecoration(),
                                    child: TextFormField(
                                      decoration: _getInputDecoration("Wiederholung", dropdown: true),
                                      controller: _repetitionController,
                                      validator: _validateRepetition,
                                      onSaved: _saveRepetition,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _getDeleteButton()
          ]
      ),
    );
  }

  Widget _getTimeField(String hintText, DateTime initialDate) {
    final format = DateFormat("HH:mm");
    return DateTimeField(
      format: format,
      resetIcon: null,
      onShowPicker: (context, currentValue) async {
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(currentValue ?? DateTime.now()),
        );
        if(time != null)
          return DateTimeField.convert(time);
        else
          return null;
      },
      decoration: _getInputDecoration(hintText),
      initialValue: initialDate,
      validator: hintText == "Beginn" ? _validateStartTime : _validateEndTime,
      onSaved: hintText == "Beginn" ? _saveStartTime : _saveEndTime,
    );
  }

  Widget _getDeleteButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, right: 8.0),
      child: Align(
        alignment: Alignment.centerRight,
        child: InkWell(
          onTap: () async {
            setState(() {
              _occurrenceDeleted = true;
            });
            await Future.delayed(Duration(milliseconds: 300), () => widget.onDelete(widget.index));
          },
          child: Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(18)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 2,
                    spreadRadius: 0,
                  )
                ]
            ),
            child: Center(child: Icon(Icons.clear, color: Theme.of(context).primaryColor, size: 24,)),
          ),
        ),
      ),
    );
  }
}
