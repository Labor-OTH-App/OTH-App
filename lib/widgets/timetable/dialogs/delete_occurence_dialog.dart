import 'package:flutter/material.dart';
import 'package:oth_app/models/timetable/add_subject_screen_arguments.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/screens/timetable/add_subject_screen.dart';
import 'package:oth_app/widgets/oth_delete_dialog.dart';

class DeleteOccurrenceDialog extends StatelessWidget {
  final Subject subject;

  static const BUTTON_HEIGHT = 48.0;

  const DeleteOccurrenceDialog({Key key, this.subject}) : super(key: key);

  //after clicked on Serienelement löschen
  void _deleteOccurrence(BuildContext context) async {
    Navigator.of(context).pop("Serienelement");
  }

  //after clicked on Serie löschen
  void _deleteMaster(BuildContext context) {
    Navigator.of(context).pop("Serie");
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Was möchtest du löschen?"),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8.0))),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _getButton(context, "Serienelement löschen",
                () => _deleteOccurrence(context)),
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: _getButton(
                  context, "Serie löschen", () => _deleteMaster(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getButton(
      BuildContext context, String text, GestureTapCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          Expanded(
            child: Container(
              height: BUTTON_HEIGHT,
              decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                  color: Theme.of(context).primaryColor),
              child: Center(
                  child: Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              )),
            ),
          ),
        ],
      ),
    );
  }
}
