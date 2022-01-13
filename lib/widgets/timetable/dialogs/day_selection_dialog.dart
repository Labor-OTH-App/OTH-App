import 'package:flutter/material.dart';

class DaySelectionDialog extends StatefulWidget {
  final int selectedWeekday;

  const DaySelectionDialog({Key key, this.selectedWeekday}) : super(key: key);

  @override
  _DaySelectionDialogState createState() => _DaySelectionDialogState();
}

class _DaySelectionDialogState extends State<DaySelectionDialog> {
  static const DAYS = [
    "Montag",
    "Dienstag",
    "Mittwoch",
    "Donnerstag",
    "Freitag",
    "Samstag"
  ];
  int _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.selectedWeekday;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Wähle den Tag"),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: ListView.builder(
          shrinkWrap: true,
          primary: true,
          itemCount: DAYS.length,
          itemBuilder: (context, index) {
            return RadioListTile(
              activeColor: Theme.of(context).primaryColor,
              groupValue: _selectedDay,
              value: index,
              title: Text(DAYS[index]),
              onChanged: (newVal) {
                setState(() {
                  _selectedDay = newVal;
                });
              },
            );
          },
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: Text(
            'Abbrechen',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
          child: Text(
            'Ok',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: () {
            Navigator.of(context).pop(_selectedDay);
          },
        )
      ],
    );
  }
}
