import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/models/timetable/subject.dart';

class DeleteOccurrenceDialog extends StatelessWidget {
  final Subject subject;

  static const buttonHeight = 48.0;

  const DeleteOccurrenceDialog({Key key, this.subject}) : super(key: key);

  //after clicked on Serienelement löschen
  void _deleteOccurrence(BuildContext context) {
    //"Serienelement"
    Navigator.of(context).pop(true);
  }

  //after clicked on Serie löschen
  void _deleteMaster(BuildContext context) {
    //"Serie"
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(loc.timetable_dialogs_delete_occurrence_dialog_title),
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
              loc.timetable_dialogs_delete_occurrence_dialog_element,
              () => _deleteOccurrence(context),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _getButton(
                context,
                loc.timetable_dialogs_delete_occurrence_dialog_row,
                () => _deleteMaster(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getButton(
    BuildContext context,
    String text,
    GestureTapCallback onTap,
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
                child: Center(
                  child: Text(
                    text,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Subject>('subject', subject));
  }
}
