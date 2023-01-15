import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/models/timetable/add_subject_screen_arguments.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/screens/timetable/add_subject_screen.dart';

class EditOccurrenceDialog extends StatelessWidget {
  final Subject subject;

  static const buttonHeight = 48.0;

  const EditOccurrenceDialog({Key key, this.subject}) : super(key: key);

  void _editOccurrence(BuildContext context) {
    Navigator.of(context).pop(true);
  }

  void _editMaster(BuildContext context) {
    // pop EditOccurrenceDialog
    Navigator.of(context).pop();
    unawaited(
      Navigator.of(context).pushNamed(
        AddSubjectScreen.routeName,
        arguments: AddSubjectScreenArguments(subject: subject),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(loc.timetable_dialogs_edit_occurrence_dialog_title),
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
              loc.timetable_dialogs_edit_occurrence_dialog_element,
              () => _editOccurrence(context),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _getButton(
                context,
                loc.timetable_dialogs_edit_occurrence_dialog_row,
                () => _editMaster(context),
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
