import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_datetime_picker_bdaya/flutter_datetime_picker_bdaya.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/university_room/room_bloc.dart';
import 'package:oth_app/blocs/university_room/room_state.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/university_room/university_room.dart';
import 'package:oth_app/widgets/timetable/dialogs/day_selection_dialog.dart';
import 'package:oth_app/widgets/timetable/dialogs/repetition_selection_dialog.dart';
import 'package:oth_app/widgets/timetable/dialogs/time_selection_dialog.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// TODO: Check localization! Changed many stuff in addition to date_helper.dart
class OccurrenceForm extends StatefulWidget {
  final Occurrence occurrence;
  final Function(Occurrence, bool) onSaved;
  final Function(String) onChanged;
  final Function(Occurrence, bool) onDeleted;
  final Function onAdded;
  final bool last;
  final DateTime timeSlotStartDate;

  const OccurrenceForm(
      {Key key,
      this.occurrence,
      this.onSaved,
      this.onChanged,
      this.onDeleted,
      this.onAdded,
      this.last,
      this.timeSlotStartDate})
      : super(key: key);

  @override
  _OccurrenceFormState createState() => _OccurrenceFormState();
}

class _OccurrenceFormState extends State<OccurrenceForm> {
  static const BACKGROUND_COLOR = Color.fromRGBO(189, 189, 189, 1);
  static const TEXT_COLOR = Color.fromRGBO(115, 115, 115, 1);
  static const DROPDOWN_COLOR = Color.fromRGBO(51, 51, 51, 1);
  static const BORDER_RADIUS = 8.0;
  static const TEXT_FIELD_HEIGHT = 48.0;
  static const DROPDOWN_ICON_SIZE = 34.0;

  AppLocalizations _loc;

  Occurrence _occurrence;
  TextEditingController _dayController;
  TextEditingController _repetitionController;
  TextEditingController _startTimeController;
  TextEditingController _endTimeController;
  bool _exerciseValue;
  bool _reminderValue;
  bool _occurrenceDeleted = false;
  bool _error = false;
  DateTime _startTime;
  DateTime _endTime;
  List<UniversityRoom> _rooms = [];
  TextEditingController _roomController;

  @override
  void initState() {
    super.initState();
    _occurrence = widget.occurrence ?? Occurrence(id: const Uuid().v1());
    // pre fill values for start and end time if available
    if (widget.timeSlotStartDate != null) {
      _occurrence.startTime = widget.timeSlotStartDate;
      _occurrence.endTime = widget.timeSlotStartDate.add(
        const Duration(minutes: 90),
      );
    }

    SchedulerBinding.instance.addPostFrameCallback((_) {
      _repetitionController = TextEditingController(
        text: _newOccurrence()
            // Weekly repetition as default
            ? DateHelper.getLocalizedRepetitionIntervalsByRepetition(
                context,
                Repetition.weekly,
              )
            : DateHelper.getLocalizedRepetitionIntervalsByRepetition(
                context,
                _occurrence.repetition,
              ),
      );

      _repetitionController.addListener(() => widget.onChanged(''));
      if (_repetitionController.value.text ==
          DateHelper.getLocalizedRepetitionIntervalsByIndex(context, 1)) {
        _dayController = TextEditingController(
          text: _occurrence.startTime == null
              ? null
              : DateHelper.getLocalizedWeekdayByIndex(
                  context, _occurrence.startTime.weekday - 1),
        );
      } else {
        _dayController = TextEditingController(
            text: _occurrence.startTime == null
                ? null
                : DateFormat.MMMEd('de_DE').format(_occurrence.startTime));
      }
      _dayController.addListener(() => widget.onChanged(''));
      _startTime = _occurrence.startTime;
      _endTime = _occurrence.endTime;
      _startTimeController = TextEditingController(
          text: _occurrence.startTime == null
              ? null
              : DateFormat('HH:mm').format(_startTime));
      _startTimeController.addListener(() => widget.onChanged(''));
      _endTimeController = TextEditingController(
          text: _occurrence.endTime == null
              ? null
              : DateFormat('HH:mm').format(_endTime));
      _endTimeController.addListener(() => widget.onChanged(''));
      _exerciseValue = _newOccurrence() ? false : _occurrence.exercise;
      _reminderValue = _newOccurrence() ? false : _occurrence.reminder ?? false;
      _roomController = TextEditingController(
          text: _newOccurrence() ? null : _occurrence.room);

      if (mounted) {
        setState(() {});
      }
    });
  }

  List<UniversityRoom> _getRoomSuggestions(String query) {
    List<UniversityRoom> rooms = [];
    for (UniversityRoom r in _rooms) {
      if (r.name.toLowerCase().contains(query.toLowerCase()) ||
          r.longName.toLowerCase().contains(query.toLowerCase())) rooms.add(r);
    }
    rooms.sort((lecture1, lecture2) => lecture1.name.compareTo(lecture2.name));
    return rooms;
  }

  InputDecoration _getInputDecoration(String hintText,
      {bool dropdown = false, bool ignoreError = false}) {
    // makes it possible to ignore error, so color is not changed to red
    bool error = _error;
    if (ignoreError) error = false;

    return InputDecoration(
      hintText: hintText,
      errorMaxLines: 1,
      errorText: 'Null',
      errorStyle: const TextStyle(fontSize: 0, color: Colors.transparent),
      contentPadding: dropdown
          ? const EdgeInsets.only(left: 4.0, top: 23, bottom: 6.0)
          : const EdgeInsets.only(left: 4.0, top: 0),
      border: InputBorder.none,
      hintStyle: TextStyle(color: error ? Colors.red.shade700 : TEXT_COLOR),
      suffixIcon: dropdown
          ? Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Icon(
                Icons.keyboard_arrow_down,
                size: DROPDOWN_ICON_SIZE,
                color: DROPDOWN_COLOR,
                semanticLabel: _loc.timetable_occurrence_form_unfold,
              ),
            )
          : null,
    );
  }

  BoxDecoration _getBoxDecoration() {
    return const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(BORDER_RADIUS)));
  }

  bool _newOccurrence() {
    return _occurrence.room == null;
  }

  String _validateNull(String _) {
    return null;
  }

  String _validateDay(String day) {
    if (day == null || day == '') {
      _error = true;

      setState(() {});
      return _loc.timetable_occurrence_form_validate_day;
    }
    return null;
  }

  void _saveDay(String day) {
    Day d = Day.values
        .firstWhere((element) => element.name == day, orElse: () => null);

    if (d != null) {
      int weekday = d.index + 1;

      DateTime now = DateTime.now();
      if (now.weekday - weekday < 0) {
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
  }

  String _validateStartTime(String _) {
    if (_startTime == null ||
        _startTime.isBefore(DateTime(
            _startTime.year, _startTime.month, _startTime.day, 8, 15)) ||
        _startTime.isAfter(DateTime(
            _startTime.year, _startTime.month, _startTime.day, 19, 00))) {
      setState(() {
        _error = true;
      });
      return _loc.timetable_occurrence_form_validate_start_time;
    }
    return null;
  }

  void _saveStartTime(String _) {
    DateTime savedStartTime = _occurrence.startTime;
    _occurrence.startTime = DateTime(savedStartTime.year, savedStartTime.month,
        savedStartTime.day, _startTime.hour, _startTime.minute);
  }

  String _validateEndTime(String _) {
    if (_endTime == null ||
        _endTime.isBefore(
            DateTime(_endTime.year, _endTime.month, _endTime.day, 9, 45)) ||
        _endTime.isAfter(
            DateTime(_endTime.year, _endTime.month, _endTime.day, 20, 30))) {
      setState(() {
        _error = true;
      });
      return _loc.timetable_occurrence_form_validate_end_time;
    }
    return null;
  }

  void _saveEndTime(String _) {
    DateTime savedEndTime = _occurrence.endTime;
    _occurrence.endTime = DateTime(savedEndTime.year, savedEndTime.month,
        savedEndTime.day, _endTime.hour, _endTime.minute);
  }

  // UNUSED
  // ignore: unused_element
  String _validateRoom(String room) {
    if (room == null || room == '') {
      setState(() {
        _error = true;
      });
      return _loc.timetable_occurrence_form_validate_room;
    }
    return null;
  }

  void _saveRoom(String room) {
    _occurrence.room = room;
  }

  String _validateRepetition(String repetition) {
    if (repetition == null || repetition == '') {
      setState(() {
        _error = true;
      });
      return _loc.timetable_occurrence_form_validate_repetition;
    }
    return null;
  }

  void _saveRepetition(String repetition) {
    int index = DateHelper.getIndexByLocalizedRepetition(context, repetition);
    _occurrence.repetition = RepetitionEnumMap.entries.elementAt(index).key;

    _occurrence.exercise = _exerciseValue;
    _occurrence.reminder = _reminderValue;
    widget.onSaved(_occurrence, _occurrenceDeleted);
  }

  void _openDaySelectionDialog(int selectedWeekday) async {
    FocusScope.of(context).requestFocus(FocusNode());

    await Future.delayed(const Duration(milliseconds: 80), () async {
      final result = await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return DaySelectionDialog(
              selectedWeekday: selectedWeekday,
            );
          });
      if (result != null) {
        _dayController.text =
            DateHelper.getLocalizedWeekdayByIndex(context, result);
      }
    });
  }

  void _openDateSelection() {
    DatePicker.showDatePicker(context,
        currentTime: DateTime.now(),
        minTime: DateTime.now(), onConfirm: (date) {
      _occurrence.startTime = date;
      _occurrence.endTime = date;
      _dayController.text =
          DateFormat.MMMEd('de_DE').format(_occurrence.startTime);
    }, showTitleActions: true, locale: LocaleType.de);
  }

  void _openTimeSelectionDialog(String selectedTime, bool startTime) async {
    FocusScope.of(context).requestFocus(FocusNode());

    await Future.delayed(const Duration(milliseconds: 80), () async {
      final result = await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return TimeSelectionDialog(
              selectedTime: selectedTime,
              startTime: startTime,
            );
          });
      if (result != null) {
        if (startTime) {
          _startTime = result;
          _startTimeController.text = DateFormat('HH:mm').format(_startTime);
          if (_endTime != null && _startTime.isAfter(_endTime) ||
              _endTimeController.text == '') {
            _endTime = _startTime.add(const Duration(hours: 1, minutes: 30));
            _endTimeController.text = DateFormat('HH:mm').format(_endTime);
          }
        } else {
          _endTime = result;
          _endTimeController.text = DateFormat('HH:mm').format(_endTime);
          if (_startTime != null && _endTime.isBefore(_startTime) ||
              _startTimeController.text == '') {
            _startTime =
                _endTime.subtract(const Duration(hours: 1, minutes: 30));
            _startTimeController.text = DateFormat('HH:mm').format(_startTime);
          }
        }
      }
    });
  }

  void _openRepetitionSelectionDialog(int selectedRepetition) async {
    FocusScope.of(context).requestFocus(FocusNode());

    await Future.delayed(const Duration(milliseconds: 80), () async {
      final result = await showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return RepetitionSelectionDialog(
            selectedRepetition: selectedRepetition,
          );
        },
      );

      if (result != null) {
        _repetitionController.text =
            DateHelper.getLocalizedRepetitionIntervalsByIndex(context, result);
      }

      String repetition = _repetitionController.value.text;

      if (repetition != Repetition.weekly.name) {
        if (Repetition.values.firstWhere(
                (e) => e.name == _dayController.value.text,
                orElse: () => null) !=
            null) {
          _dayController.clear();
        } else {
          // prevents substring on empty string
          if (_dayController.value.text.length >= 2) {
            // get day abbreviation e. g. Mo
            String dayAbbreviation = _dayController.value.text.substring(0, 2);
            // map day abbreviation to day
            for (Day day in Day.values) {
              if (day.name.contains(dayAbbreviation)) {
                _dayController.text = day.name;
                break;
              }
            }
          }

          if (Repetition.values.firstWhere(
                  (e) => e.name == _dayController.value.text,
                  orElse: () => null) ==
              null) {
            _dayController.clear();
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AnimatedCrossFade(
      crossFadeState: _occurrenceDeleted
          ? CrossFadeState.showFirst
          : CrossFadeState.showSecond,
      duration: const Duration(milliseconds: 300),
      firstChild: Container(),
      secondChild: _getOccurrenceFields(),
    );
  }

  Widget _getOccurrenceFields() {
    return Column(
      children: [
        Stack(children: [
          _getOccurrenceCard(),
          _getDeleteButton(),
        ]),
        widget.last ? _getAddButton() : Container(),
      ],
    );
  }

  Widget _getOccurrenceCard() {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0, top: 16.0),
      child: Container(
        decoration: const BoxDecoration(
            color: BACKGROUND_COLOR,
            borderRadius: BorderRadius.all(Radius.circular(BORDER_RADIUS)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 2,
                spreadRadius: 0,
              )
            ]),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _getOccurrenceTitle(),
              _getRepetitionField(),
              _getDayAndType(),
              _getReminder(),
              _getTimesAndRoom(),
              widget.last
                  ? const SizedBox(
                      height: 22,
                    )
                  : Container(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getOccurrenceTitle() {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, top: 4.0, bottom: 4.0),
      child: Text(
        _loc.timetable_occurrence_form_occurrence_title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _getDayAndType() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _getDayField(),
          _getSwitch(
            _loc.timetable_occurrence_form_lecture_abbr,
            _loc.timetable_occurrence_form_exercise_abbr,
            _exerciseValue,
            (nV) => _exerciseValue = nV,
          )
        ],
      ),
    );
  }

  Widget _getReminder() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: (MediaQuery.of(context).size.width - TEXT_FIELD_HEIGHT) / 2,
            child: Text(
              _loc.timetable_occurrence_form_reminder,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          _getSwitch(
            _loc.timetable_occurrence_form_reminder_off,
            _loc.timetable_occurrence_form_reminder_on,
            _reminderValue,
            (nV) => _reminderValue = nV,
          )
        ],
      ),
    );
  }

  Widget _getTimesAndRoom() {
    return Padding(
      padding: const EdgeInsets.only(top: 5.0, bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _getStartTimeField(),
          _getEndTimeField(),
          _getRoomField(),
        ],
      ),
    );
  }

  Widget _getDayField() {
    return InkWell(
      onTap: () {
        if (_repetitionController.value.text == Repetition.weekly.name) {
          _openDaySelectionDialog(
            DateHelper.getIndexByLocalizedString(context, _dayController.text),
          );
        } else {
          _openDateSelection();
        }
      },
      child: IgnorePointer(
        child: Container(
          width: (MediaQuery.of(context).size.width - TEXT_FIELD_HEIGHT) / 2,
          decoration: _getBoxDecoration(),
          child: SizedBox(
            height: TEXT_FIELD_HEIGHT,
            child: TextFormField(
              decoration: _getInputDecoration(
                  _repetitionController?.value?.text == Repetition.weekly.name
                      ? _loc.timetable_occurrence_form_day_field_day
                      : _loc.timetable_occurrence_form_day_field_date,
                  dropdown: true),
              controller: _dayController,
              validator: _occurrenceDeleted ? _validateNull : _validateDay,
              onSaved: (_occurrenceDeleted ||
                      _repetitionController?.value?.text !=
                          Repetition.weekly.name)
                  ? null
                  : _saveDay,
            ),
          ),
        ),
      ),
    );
  }

  Widget _getSwitch(String option1, String option2, bool value,
      ValueChanged<bool> updateValue) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - TEXT_FIELD_HEIGHT) / 2,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            option1,
            style: TextStyle(
              fontWeight: (value != null && value)
                  ? FontWeight.normal
                  : FontWeight.bold,
            ),
          ),
          Transform.scale(
            scale: 1.2,
            child: Switch(
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white,
              activeColor: Theme.of(context).primaryColor,
              inactiveThumbColor: Theme.of(context).primaryColor,
              value: value,
              onChanged: (newValue) {
                widget.onChanged('');
                updateValue(newValue);

                setState(() {});
              },
            ),
          ),
          Text(
            option2,
            style: TextStyle(
              fontWeight: (value != null && value)
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _getStartTimeField() {
    return Container(
        width: (MediaQuery.of(context).size.width - 62) / 3,
        height: TEXT_FIELD_HEIGHT,
        decoration: _getBoxDecoration(),
        child: _getTimeField(_loc.timetable_occurrence_form_start_time));
  }

  Widget _getEndTimeField() {
    return Container(
        width: (MediaQuery.of(context).size.width - 62) / 3,
        height: TEXT_FIELD_HEIGHT,
        decoration: _getBoxDecoration(),
        child: _getTimeField(_loc.timetable_occurrence_form_end_time));
  }

  Widget _getRoomField() {
    return Container(
      width: (MediaQuery.of(context).size.width - 62) / 3,
      height: TEXT_FIELD_HEIGHT,
      decoration: _getBoxDecoration(),
      child: BlocBuilder<RoomBloc, RoomState>(
          bloc: BlocProvider.of<RoomBloc>(context),
          builder: (BuildContext context, RoomState state) {
            if (state is RoomLoaded) {
              _rooms = state.rooms;
              return _buildTypeAheadFormField();
            }
            return _buildDefaultTextFormField();
          }),
    );
  }

  Widget _buildTypeAheadFormField() {
    return TypeAheadFormField<UniversityRoom>(
      itemBuilder: (context, suggestion) {
        return ListTile(
          title: Text(suggestion.name),
        );
      },
      suggestionsCallback: _getRoomSuggestions,
      noItemsFoundBuilder: _getNoItemsFoundWidget,
      onSuggestionSelected: (suggestion) {
        _roomController.text = suggestion.name;
      },
      textFieldConfiguration: TextFieldConfiguration(
        decoration: _getInputDecoration(_loc.timetable_occurrence_form_room),
        onChanged: (text) {
          widget.onChanged(text);
        },
        controller: _roomController,
      ),
      onSaved: _occurrenceDeleted ? null : _saveRoom,
    );
  }

  Widget _getNoItemsFoundWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        _loc.timetable_occurrence_form_no_suggestions_found,
        style:
            TextStyle(color: Theme.of(context).disabledColor, fontSize: 16.0),
      ),
    );
  }

  Widget _buildDefaultTextFormField() {
    return TextFormField(
      // ignoreError so room field is not drawn in red
      decoration: _getInputDecoration(
        _loc.timetable_occurrence_form_default_text_field,
        ignoreError: true,
      ),
      initialValue: _newOccurrence() ? null : _occurrence.room,
      onChanged: widget.onChanged,
      onSaved: _occurrenceDeleted ? null : _saveRoom,
    );
  }

  Widget _getRepetitionField() {
    return InkWell(
      onTap: () => _openRepetitionSelectionDialog(
        DateHelper.getIndexByLocalizedRepetition(
          context,
          _repetitionController.text,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: IgnorePointer(
          child: Container(
            height: TEXT_FIELD_HEIGHT,
            decoration: _getBoxDecoration(),
            child: TextFormField(
              decoration: _getInputDecoration(
                _loc.timetable_occurrence_form_repetition_text_field,
                dropdown: true,
              ),
              controller: _repetitionController,
              validator:
                  _occurrenceDeleted ? _validateNull : _validateRepetition,
              onSaved: _occurrenceDeleted ? null : _saveRepetition,
            ),
          ),
        ),
      ),
    );
  }

  Widget _getTimeField(String hintText) {
    bool startTime = hintText == _loc.timetable_occurrence_form_time_text_field;
    return InkWell(
      onTap: () => _openTimeSelectionDialog(
          startTime
              ? (_startTimeController.text == ''
                  ? '08:15'
                  : _startTimeController.text)
              : (_endTimeController.text == ''
                  ? '09:45'
                  : _endTimeController.text),
          startTime),
      child: IgnorePointer(
        child: TextFormField(
          controller: startTime ? _startTimeController : _endTimeController,
          decoration: _getInputDecoration(hintText),
          validator: _occurrenceDeleted
              ? _validateNull
              : (startTime ? _validateStartTime : _validateEndTime),
          onSaved: _occurrenceDeleted
              ? null
              : (startTime ? _saveStartTime : _saveEndTime),
        ),
      ),
    );
  }

  Widget _getDeleteButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0, right: 8.0),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          height: TEXT_FIELD_HEIGHT,
          width: TEXT_FIELD_HEIGHT,
          decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.all(Radius.circular(TEXT_FIELD_HEIGHT / 2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                  spreadRadius: 0,
                )
              ]),
          child: IconButton(
              icon: Icon(
                Icons.clear,
                color: Theme.of(context).primaryColor,
              ),
              alignment: Alignment.center,
              splashRadius: 25,
              tooltip: _loc.timetable_occurrence_form_delete_button,
              padding: const EdgeInsets.all(0.0),
              onPressed: () {
                if (widget.last) {
                  widget.onDeleted(_occurrence, true);
                } else {
                  widget.onDeleted(_occurrence, false);
                }
                setState(() {
                  _occurrenceDeleted = true;
                });
              }),
        ),
      ),
    );
  }

  Widget _getAddButton() {
    return Container(
      margin: const EdgeInsets.all(15),
      child: Ink(
        padding: const EdgeInsets.all(5),
        decoration: const ShapeDecoration(
          color: Colors.white,
          shape: CircleBorder(),
        ),
        child: IconButton(
          icon: Icon(Icons.add, color: Theme.of(context).primaryColor),
          tooltip: _loc.timetable_occurrence_form_add_button,
          onPressed: widget.onAdded,
        ),
      ),
    );
  }
}
