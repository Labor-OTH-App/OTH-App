import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';

class RepetitionSelectionDialog extends StatefulWidget {
  final int selectedRepetition;

  const RepetitionSelectionDialog({Key key, this.selectedRepetition})
      : super(key: key);

  @override
  _RepetitionSelectionDialogState createState() =>
      _RepetitionSelectionDialogState();
}

class _RepetitionSelectionDialogState extends State<RepetitionSelectionDialog> {
  AppLocalizations _loc;
  int _selectedRepetition;

  @override
  void initState() {
    super.initState();
    _selectedRepetition = widget.selectedRepetition;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(_loc.timetable_dialogs_repetition_title),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: ListView.builder(
          shrinkWrap: true,
          primary: true,
          itemCount: 3,
          itemBuilder: (context, index) {
            return RadioListTile(
              activeColor: Theme.of(context).primaryColor,
              groupValue: _selectedRepetition,
              value: index,
              title: Text(
                DateHelper.getLocalizedRepetitionIntervalsByIndex(
                  context,
                  index,
                ),
              ),
              onChanged: (newVal) {
                _selectedRepetition = newVal;
                setState(() {});
              },
            );
          },
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: Text(
            _loc.timetable_dialogs_repetition_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
          child: Text(
            _loc.timetable_dialogs_repetition_okay,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: () {
            Navigator.of(context).pop(_selectedRepetition);
          },
        )
      ],
    );
  }
}
