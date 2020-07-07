import 'package:flutter/material.dart';

class RepetitionSelectionDialog extends StatefulWidget {
  final int selectedRepetition;

  RepetitionSelectionDialog({this.selectedRepetition});

  @override
  _RepetitionSelectionDialogState createState() => _RepetitionSelectionDialogState();
}

class _RepetitionSelectionDialogState extends State<RepetitionSelectionDialog> {

  static const REPETITION = ["einmalig", "wöchentlich", "zwei-wöchentlich", "monatlich"];
  int _selectedRepetition;

  @override
  void initState() {
    super.initState();
    _selectedRepetition = widget.selectedRepetition;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Wähle den Zeitintervall"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: MediaQuery.of(context).size.width * 0.9,
            child: ListView.builder(
              shrinkWrap: true,
              primary: true,
              itemCount: REPETITION.length,
              itemBuilder: (context, index) {
                return RadioListTile(
                  activeColor: Theme
                      .of(context)
                      .primaryColor,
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
        ],
      ),
      actions: <Widget>[
        FlatButton(
          child: Text('Abbrechen', style: TextStyle(color: Theme.of(context).primaryColor),),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        FlatButton(
          child: Text('Ok', style: TextStyle(color: Theme.of(context).primaryColor),),
          onPressed: () {
            Navigator.of(context).pop(_selectedRepetition);
          },
        )
      ],
    );
  }
}