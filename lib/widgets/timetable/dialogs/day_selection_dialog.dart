import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';

class DaySelectionDialog extends StatefulWidget {
  final int selectedWeekday;

  const DaySelectionDialog({Key key, this.selectedWeekday}) : super(key: key);

  @override
  State<DaySelectionDialog> createState() => _DaySelectionDialogState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('selectedWeekday', selectedWeekday));
  }
}

class _DaySelectionDialogState extends State<DaySelectionDialog> {
  AppLocalizations _loc;
  int _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.selectedWeekday;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(_loc.timetable_dialogs_day_selection_title),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: ListView.builder(
          shrinkWrap: true,
          primary: true,
          itemCount: 7,
          itemBuilder: (context, index) => RadioListTile(
            activeColor: Theme.of(context).primaryColor,
            groupValue: _selectedDay,
            value: index,
            title: Text(
              getLocalizedWeekdayByIndex(context, index),
            ),
            onChanged: (newVal) {
              _selectedDay = newVal;
              setState(() {});
            },
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: Text(
            _loc.timetable_dialogs_day_selection_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        TextButton(
          child: Text(
            _loc.timetable_dialogs_day_selection_okay,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: () => Navigator.of(context).pop(_selectedDay),
        )
      ],
    );
  }
}
