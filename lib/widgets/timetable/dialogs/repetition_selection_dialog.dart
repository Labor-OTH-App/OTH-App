import 'package:flutter/material.dart';

class RepetitionSelectionDialog extends StatefulWidget {
  final int selectedRepetition;

  const RepetitionSelectionDialog({Key key, this.selectedRepetition})
      : super(key: key);

  @override
  _RepetitionSelectionDialogState createState() =>
      _RepetitionSelectionDialogState();
}

class _RepetitionSelectionDialogState extends State<RepetitionSelectionDialog> {
  static const REPETITION = [
    "einmalig",
    "wöchentlich",
    "zwei-wöchentlich",
    "vier-wöchentlich"
  ];
  int _selectedRepetition;

  @override
  void initState() {
    super.initState();
    _selectedRepetition = widget.selectedRepetition;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Wähle das Zeitintervall"),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: ListView.builder(
          shrinkWrap: true,
          primary: true,
          itemCount: REPETITION.length,
          itemBuilder: (context, index) {
            return RadioListTile(
              activeColor: Theme.of(context).primaryColor,
              groupValue: _selectedRepetition,
              value: index,
              title: Text(REPETITION[index]),
              onChanged: (newVal) {
                setState(() {
                  _selectedRepetition = newVal;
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
            Navigator.of(context).pop(_selectedRepetition);
          },
        )
      ],
    );
  }
}
