import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_bdaya/flutter_datetime_picker_bdaya.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TimeSelectionDialog extends StatefulWidget {
  const TimeSelectionDialog({Key key, this.selectedTime, this.startTime})
      : super(key: key);

  final String selectedTime;
  final bool startTime;

  @override
  State<TimeSelectionDialog> createState() => _TimeSelectionDialogState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('selectedTime', selectedTime))
      ..add(DiagnosticsProperty<bool>('startTime', startTime));
  }
}

class _TimeSelectionDialogState extends State<TimeSelectionDialog> {
  static const startTimes = <String>[
    '08:15',
    '10:00',
    '11:45',
    '12:00',
    '13:45',
    '15:30',
    '17:15',
    '19:00'
  ];
  static const endTimes = <String>[
    '09:45',
    '11:30',
    '13:15',
    '13:30',
    '15:15',
    '17:00',
    '18:45',
    '20:30'
  ];

  AppLocalizations _loc;
  int _selectedValue;
  bool _startTime;
  DateTime _selectedTime;

  @override
  void initState() {
    super.initState();
    _startTime = widget.startTime;
    _selectedValue = _startTime
        ? startTimes.indexOf(widget.selectedTime)
        : endTimes.indexOf(widget.selectedTime);
    if (_selectedValue == -1) {
      _selectedValue = 7;
    }
  }

  DateTime _getDateTimeFromString(String time) {
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(time.split(':').first),
      int.parse(time.split(':').last),
    );
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(
        _startTime
            ? _loc.timetable_dialogs_time_selection_title
            : _loc.timetable_dialogs_time_selection_title_end,
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: ListView.builder(
          shrinkWrap: true,
          primary: true,
          itemCount: startTimes.length + 1,
          itemBuilder: (context, index) {
            if (index != startTimes.length) {
              return RadioListTile(
                activeColor: Theme.of(context).primaryColor,
                groupValue: _selectedValue,
                value: index,
                title: Text(_startTime ? startTimes[index] : endTimes[index]),
                onChanged: (newVal) {
                  setState(() {
                    _selectedValue = newVal;
                  });
                },
              );
            } else {
              return RadioListTile(
                activeColor: Theme.of(context).primaryColor,
                groupValue: _selectedValue,
                value: index,
                title: Text(_loc.timetable_dialogs_time_selection_manual),
                toggleable: true,
                onChanged: (newVal) async => DatePicker.showTimePicker(
                  context,
                  currentTime: DateTime.now(),
                  onConfirm: (date) {
                    _selectedTime = date;
                    setState(() {
                      _selectedValue = newVal;
                    });
                    Navigator.of(context).pop(_selectedTime);
                  },
                  showSecondsColumn: false,
                  showTitleActions: true,
                  locale: LocaleType.de,
                ),
              );
            }
          },
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: Text(
            _loc.timetable_dialogs_time_selection_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        TextButton(
          onPressed: () {
            if (_selectedValue != 8) {
              _selectedTime = _startTime
                  ? _getDateTimeFromString(startTimes[_selectedValue])
                  : _getDateTimeFromString(endTimes[_selectedValue]);
            }
            Navigator.of(context).pop(_selectedTime);
          },
          child: Text(
            _loc.timetable_dialogs_time_selection_okay,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        )
      ],
    );
  }
}
