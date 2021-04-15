import 'package:flutter/material.dart';
import 'package:oth_app/widgets/faculty_selection.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';
import '../providers/config.dart';


class FacultySelectionDialog extends StatefulWidget {

  @override
  _FacultySelectionDialogState createState() => _FacultySelectionDialogState();
}

class _FacultySelectionDialogState extends State<FacultySelectionDialog> {

  String _newFaculty;

  void _setNewFaculty(String newFaculty) {
    setState(() {
      _newFaculty = newFaculty;
    });
  }

  @override
  void initState() {
    super.initState();
    _newFaculty = Provider.of<Config>(context, listen: false).getSelectedFaculty();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Wähle deine Fakultät"),
      content: FacultySelection(newFaculty: _newFaculty, setNewFaculty: _setNewFaculty),
      actions: <Widget>[
        Consumer<Config>(
          builder: (ctx, config, _) => FlatButton(
            child: Text("Ok"),
            onPressed: () {
              config.storeConfigData(_newFaculty);
              Navigator.of(context).pop();
            },
          ),
        )
      ],
    );
  }
}