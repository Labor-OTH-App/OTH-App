import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_bdaya/flutter_datetime_picker_bdaya.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/widgets/timetable/dialogs/time_selection_dialog.dart';

class EditOccurrenceDateDialog extends StatefulWidget {
  final DateTime oldStartDate;
  final DateTime oldEndDate;

  const EditOccurrenceDateDialog({Key key, this.oldStartDate, this.oldEndDate})
      : super(key: key);

  @override
  State<EditOccurrenceDateDialog> createState() =>
      _EditOccurrenceDateDialogState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateTime>('oldStartDate', oldStartDate));
    properties.add(DiagnosticsProperty<DateTime>('oldEndDate', oldEndDate));
  }
}

class _EditOccurrenceDateDialogState extends State<EditOccurrenceDateDialog> {
  static const buttonHeight = 48.0;

  AppLocalizations _loc;
  DateTime _newStartDate;
  DateTime _newEndDate;
  bool _dateChanged = false;
  bool _startChanged = false;
  bool _endChanged = false;

  @override
  void initState() {
    _newStartDate = widget.oldStartDate;
    _newEndDate = widget.oldEndDate;
    super.initState();
  }

  Future<void> _editDate() async => DatePicker.showDatePicker(
        context,
        currentTime: _newStartDate,
        onConfirm: (date) {
          _newStartDate = DateTime(
            date.year,
            date.month,
            date.day,
            _newStartDate.hour,
            _newStartDate.minute,
          );
          _newEndDate = DateTime(
            date.year,
            date.month,
            date.day,
            _newEndDate.hour,
            _newEndDate.minute,
          );
          if (_newStartDate.year == widget.oldStartDate.year &&
              _newStartDate.month == widget.oldStartDate.month &&
              _newStartDate.day == widget.oldStartDate.day) {
            setState(() {
              _dateChanged = false;
            });
          } else if (!_dateChanged) {
            setState(() {
              _dateChanged = true;
            });
          }
        },
        showTitleActions: true,
        locale: LocaleType.de,
      );

  Future<void> _editStartTime() async {
    final result = await showDialog<DateTime>(
      context: context,
      builder: (ctx) => TimeSelectionDialog(
        selectedTime:
            '${_newStartDate.hour.toString().length == 1 ? '0${_newStartDate.hour}' : _newStartDate.hour.toString()}:${_newStartDate.minute.toString().length == 1 ? '0${_newStartDate.minute}' : _newStartDate.minute.toString()}',
        startTime: true,
      ),
    );
    if (result != null) {
      _newStartDate = DateTime(
        _newStartDate.year,
        _newStartDate.month,
        _newStartDate.day,
        result.hour,
        result.minute,
      );
      _setStartChanged();
      if (_newEndDate.isBefore(_newStartDate)) {
        _newEndDate = DateTime(
          _newEndDate.year,
          _newEndDate.month,
          _newEndDate.day,
          result.hour,
          result.minute,
        ).add(const Duration(hours: 1, minutes: 30));
        _setEndChanged();
      }
    }
  }

  void _setStartChanged() {
    if (_newStartDate.hour == widget.oldStartDate.hour &&
        _newStartDate.minute == widget.oldStartDate.minute) {
      setState(() {
        _startChanged = false;
      });
    } else if (!_startChanged) {
      setState(() {
        _startChanged = true;
      });
    }
  }

  Future<void> _editEndTime() async {
    final result = await showDialog<DateTime>(
      context: context,
      builder: (ctx) => TimeSelectionDialog(
        selectedTime:
            '${_newEndDate.hour.toString().length == 1 ? '0${_newEndDate.hour}' : _newEndDate.hour.toString()}:${_newEndDate.minute.toString().length == 1 ? '0${_newEndDate.minute}' : _newEndDate.minute.toString()}',
        startTime: false,
      ),
    );
    if (result != null) {
      _newEndDate = DateTime(
        _newEndDate.year,
        _newEndDate.month,
        _newEndDate.day,
        result.hour,
        result.minute,
      );
      _setEndChanged();
      if (_newStartDate.isAfter(_newEndDate)) {
        _newStartDate = DateTime(
          _newStartDate.year,
          _newStartDate.month,
          _newStartDate.day,
          result.hour,
          result.minute,
        ).subtract(const Duration(hours: 1, minutes: 30));
        _setStartChanged();
      }
    }
  }

  void _setEndChanged() {
    if (_newEndDate.hour == widget.oldEndDate.hour &&
        _newEndDate.minute == widget.oldEndDate.minute) {
      setState(() {
        _endChanged = false;
      });
    } else if (!_endChanged) {
      setState(() {
        _endChanged = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(_loc.timetable_dialogs_edit_occurrence_date_dialog_title),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _getButton(
              context,
              _loc.timetable_dialogs_edit_occurrence_date_dialog_date,
              _editDate,
              _dateChanged,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _getButton(
                context,
                _loc.timetable_dialogs_edit_occurrence_date_dialog_start,
                _editStartTime,
                _startChanged,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _getButton(
                context,
                _loc.timetable_dialogs_edit_occurrence_date_dialog_end,
                _editEndTime,
                _endChanged,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: Text(
            _loc.timetable_dialogs_edit_occurrence_date_dialog_cancel,
            style: TextStyle(
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop([_newStartDate, _newEndDate]),
          child: Text(
            _loc.timetable_dialogs_edit_occurrence_date_dialog_okay,
            style: TextStyle(
              color: Theme.of(context).primaryColor,
            ),
          ),
        )
      ],
    );
  }

  Widget _getButton(
    BuildContext context,
    String text,
    GestureTapCallback onTap,
    bool changed,
  ) =>
      InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: buttonHeight,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  color: Theme.of(context).primaryColor,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                      child: Text(
                        text,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    _getChangedIcon(changed),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _getChangedIcon(bool changed) => changed
      ? Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Container(
            height: 16,
            width: 16,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: Center(
              child: Icon(
                Icons.check_circle_outline,
                color: Theme.of(context).primaryColor,
                size: 16,
              ),
            ),
          ),
        )
      : Container();
}
