import 'package:datetime_picker_formfield/datetime_picker_formfield.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/widgets/timetable/day_selection_dialog.dart';
import 'package:oth_app/widgets/timetable/repetition_selection_dialog.dart';

class OccurrenceForm extends StatefulWidget {

  final Occurrence occurrence;

  OccurrenceForm({this.occurrence});

  @override
  _OccurrenceFormState createState() => _OccurrenceFormState();
}

class _OccurrenceFormState extends State<OccurrenceForm> {

  static const DAYS = ["Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag"];
  static const REPETITION = ["einmalig", "wöchentlich", "zwei-wöchentlich", "monatlich"];

  Occurrence _occurrence;
  TextEditingController _dayController;
  TextEditingController _repetitionController;
  bool _exerciseValue;

  @override
  void initState() {
    super.initState();
    _occurrence = widget.occurrence;
    _dayController = TextEditingController(text: _newOccurrence() ? null : DAYS[_occurrence.startTime.weekday - 1]);
    _repetitionController = TextEditingController(text: _newOccurrence() ? null : REPETITION[RepetitionEnumMap[_occurrence.repetition]]);
    _exerciseValue = _newOccurrence() ? false : _occurrence.exercise;
  }

  bool _newOccurrence() {
    return _occurrence == null;
  }

  void _openDaySelectionDialog(int selectedWeekday) async {
    final result = await showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return DaySelectionDialog(selectedWeekday: selectedWeekday,);
        }
    );
    if(result != null)
      _dayController.text = DAYS[result];
  }

  void _openRepetitionSelectionDialog(int selectedRepetition) async {
    final result = await showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return RepetitionSelectionDialog(selectedRepetition: selectedRepetition,);
        }
    );
    if(result != null)
      _repetitionController.text = REPETITION[result];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () => _openDaySelectionDialog(DAYS.indexWhere((day) => day == _dayController.text) == -1 ? 0 : DAYS.indexWhere((day) => day == _dayController.text)),
              child: IgnorePointer(
                child: Container(
                  width: (MediaQuery.of(context).size.width - 32) / 2,
                  child: TextFormField(
                    decoration: InputDecoration(
                      hintText: "Tag",
                      labelText: "Tag",
                      suffixIcon: Icon(Icons.arrow_drop_down, size: 42,),
                    ),
                    controller: _dayController,
                  ),
                ),
              ),
            ),
            Container(
              width: (MediaQuery.of(context).size.width - 32) / 2,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("VL"),
                  Switch(
                    activeTrackColor: Theme.of(context).primaryColor,
                    value: _exerciseValue,
                    onChanged: (newValue) {
                      setState(() {
                        _exerciseValue = newValue;
                      });
                    },
                  ),
                  Text("ÜB"),
                ],
              ),
            )
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
                width: (MediaQuery.of(context).size.width - 62) / 3,
                child: _getTimeField("Startzeit", _newOccurrence() ? null : _occurrence.startTime)
            ),
            Container(
                width: (MediaQuery.of(context).size.width - 62) / 3,
                child: _getTimeField("Endzeit", _newOccurrence() ? null : _occurrence.endTime)
            ),
            Container(
              width: (MediaQuery.of(context).size.width - 62) / 3,
              child: TextFormField(
                decoration: InputDecoration(
                  hintText: "Raum",
                  labelText: "Raum",
                ),
                initialValue: _newOccurrence() ? null : _occurrence.room,
              ),
            ),
          ],
        ),
        InkWell(
          onTap: () => _openRepetitionSelectionDialog(REPETITION.indexWhere((repetition) => repetition == _repetitionController.text) == -1 ? 1 : REPETITION.indexWhere((repetition) => repetition == _repetitionController.text)),
          child: IgnorePointer(
            child: TextFormField(
              decoration: InputDecoration(
                  hintText: "Wiederholung",
                  labelText: "Wiederholungsintervall",
                  suffixIcon: Icon(Icons.arrow_drop_down, size: 42,)
              ),
              controller: _repetitionController,
            ),
          ),
        ),
      ],
    );
  }

  Widget _getTimeField(String labelText, DateTime initialDate) {
    final format = DateFormat("HH:mm");
    return DateTimeField(
      format: format,
      resetIcon: null,
      onShowPicker: (context, currentValue) async {
        final time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(currentValue ?? DateTime.now()),
        );
        return DateTimeField.convert(time);
      },
      decoration: InputDecoration(
          hintText: labelText,
          labelText: labelText
      ),
      initialValue: initialDate,
    );
  }
}
