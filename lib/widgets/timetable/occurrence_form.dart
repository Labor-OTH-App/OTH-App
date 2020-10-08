import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/widgets/timetable/day_selection_dialog.dart';
import 'package:oth_app/widgets/timetable/repetition_selection_dialog.dart';
import 'package:oth_app/widgets/timetable/time_selection_dialog.dart';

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
  TextEditingController _startTimeController;
  TextEditingController _endTimeController;
  bool _exerciseValue;
  bool _occurrenceDeleted = false;
  bool _error = false;
  DateTime _startTime;
  DateTime _endTime;

  @override
  void initState() {
    super.initState();
    _occurrence = widget.occurrence;
    _dayController = TextEditingController(text: _newOccurrence() ? null : DAYS[_occurrence.startTime.weekday - 1]);
    _repetitionController = TextEditingController(text: _newOccurrence() ? null : REPETITION[RepetitionEnumMap[_occurrence.repetition]]);
    _startTime = _occurrence.startTime;
    _endTime = _occurrence.endTime;
    _startTimeController = TextEditingController(text: _newOccurrence() ? null : DateFormat("HH:mm").format(_startTime));
    _endTimeController = TextEditingController(text: _newOccurrence() ? null : DateFormat("HH:mm").format(_endTime));
    _exerciseValue = _newOccurrence() ? false : _occurrence.exercise;
  }

  InputDecoration _getInputDecoration(String hintText, {bool dropdown = false}) {
    return InputDecoration(
      hintText: hintText,
      errorMaxLines: 1,
      errorText: "Null",
      errorStyle: TextStyle(fontSize: 0, color: Colors.transparent),
      contentPadding: dropdown ? const EdgeInsets.only(left: 4.0, top: 12, bottom: 6.0) : const EdgeInsets.only(left: 4.0, top: -10.0),
      border: InputBorder.none,
      hintStyle: TextStyle(color: _error ? Colors.red : TEXT_COLOR),
      suffixIcon: dropdown ? Padding(
        padding: const EdgeInsets.only(top: 6.0),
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
      setState(() {
        _error = true;
      });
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
          now.add(Duration(days: (now.weekday - weekday).abs()));
    } else {
      _occurrence.startTime =
          now.subtract(Duration(days: now.weekday - weekday));
      _occurrence.endTime =
          now.subtract(Duration(days: now.weekday - weekday));
    }
  }

  String _validateStartTime(String _) {
    if(_startTime == null || _startTime.isBefore(DateTime(_startTime.year, _startTime.month, _startTime.day, 8, 15)) || _startTime.isAfter(DateTime(_startTime.year, _startTime.month, _startTime.day, 18, 45))) {
      setState(() {
        _error = true;
      });
      return "Du musst eine reguläre Startzeit angeben.";
    }
    return null;
  }

  void _saveStartTime(String _) {
    DateTime savedStartTime = _occurrence.startTime;
    _occurrence.startTime = DateTime(savedStartTime.year, savedStartTime.month, savedStartTime.day, _startTime.hour, _startTime.minute);
  }

  String _validateEndTime(String _) {
    if(_endTime == null || _endTime.isBefore(DateTime(_endTime.year, _endTime.month, _endTime.day, 9, 45)) || _endTime.isAfter(DateTime(_endTime.year, _endTime.month, _endTime.day, 20, 15))) {
      setState(() {
        _error = true;
      });
      return "Du musst einen reguläre Endzeitpunkt angeben.";
    }
    return null;
  }

  void _saveEndTime(String _) {
    DateTime savedEndTime = _occurrence.endTime;
    _occurrence.endTime = DateTime(savedEndTime.year, savedEndTime.month, savedEndTime.day, _endTime.hour, _endTime.minute);
  }

  String _validateRoom(String room) {
    if(room == null || room == "") {
      setState(() {
        _error = true;
      });
      return "Du musst den Raum der Veranstaltung angeben.";
    }
    return null;
  }

  void _saveRoom(String room) {
    _occurrence.room = room;
  }

  String _validateRepetition(String repetition) {
    if(repetition == null || repetition == "") {
      setState(() {
        _error = true;
      });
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

  void _openTimeSelectionDialog(String selectedTime, bool startTime) async {
    FocusScope.of(context).requestFocus(new FocusNode());

    await Future.delayed(Duration(milliseconds: 80), () async {
      final result = await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return TimeSelectionDialog(selectedTime: selectedTime, startTime: startTime,);
          }
      );
      if(result != null) {
        if(startTime) {
          _startTime = result;
          _startTimeController.text = DateFormat("HH:mm").format(_startTime);
          if(_startTime.isAfter(_endTime)) {
            _endTime = _startTime.add(Duration(hours: 1, minutes: 30));
            _endTimeController.text = DateFormat("HH:mm").format(_endTime);
          }
        } else {
          _endTime = result;
          _endTimeController.text = DateFormat("HH:mm").format(_endTime);
          if(_endTime.isBefore(_startTime)) {
            _startTime = _endTime.subtract(Duration(hours: 1, minutes: 30));
            _startTimeController.text = DateFormat("HH:mm").format(_startTime);
          }
        }
      }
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
                                  _getDayField(),
                                  _getTypeSwitch()
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 5.0, bottom: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _getStartTimeField(),
                                  _getEndTimeField(),
                                  _getRoomField(),
                                ],
                              ),
                            ),
                            _getRepetitionField(),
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

  Widget _getDayField() {
    return InkWell(
      onTap: () => _openDaySelectionDialog(DAYS.indexWhere((day) => day == _dayController.text) == -1 ? 0 : DAYS.indexWhere((day) => day == _dayController.text)),
      child: IgnorePointer(
        child: Container(
          width: (MediaQuery.of(context).size.width - 48) / 2,
          decoration: _getBoxDecoration(),
          child: SizedBox(
            height: TEXT_FIELD_HEIGHT,
            child: TextFormField(
              decoration: _getInputDecoration("Tag", dropdown: true),
              controller: _dayController,
              validator: _validateDay,
              onSaved: _saveDay,
            ),
          ),
        ),
      ),
    );
  }

  Widget _getTypeSwitch() {
    return Container(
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
    );
  }

  Widget _getStartTimeField() {
    return Container(
        width: (MediaQuery.of(context).size.width - 62) / 3,
        height: TEXT_FIELD_HEIGHT,
        decoration: _getBoxDecoration(),
        child: _getTimeField("Beginn")
    );
  }

  Widget _getEndTimeField() {
    return Container(
        width: (MediaQuery.of(context).size.width - 62) / 3,
        height: TEXT_FIELD_HEIGHT,
        decoration: _getBoxDecoration(),
        child: _getTimeField("Ende")
    );
  }

  Widget _getRoomField() {
    return Container(
      width: (MediaQuery.of(context).size.width - 62) / 3,
      height: TEXT_FIELD_HEIGHT,
      decoration: _getBoxDecoration(),
      child: TextFormField(
        decoration: _getInputDecoration("Raum"),
        initialValue: _newOccurrence() ? null : _occurrence.room,
        validator: _validateRoom,
        onSaved: _saveRoom,
      ),
    );
  }

  Widget _getRepetitionField() {
    return InkWell(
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
    );
  }

  Widget _getTimeField(String hintText) {
    bool startTime = hintText == "Beginn";
    return InkWell(
      onTap: () => _openTimeSelectionDialog(startTime ? (_startTimeController.text == "" ? "08:15" : _startTimeController.text) : (_endTimeController.text == "" ? "09:45" : _endTimeController.text), startTime),
      child: IgnorePointer(
        child: TextFormField(
          controller: startTime ? _startTimeController : _endTimeController,
          decoration: _getInputDecoration(hintText),
          validator: startTime ? _validateStartTime : _validateEndTime,
          onSaved: startTime ? _saveStartTime : _saveEndTime,
        ),
      ),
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
