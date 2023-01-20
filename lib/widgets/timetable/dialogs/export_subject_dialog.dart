import 'dart:async';

import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/helpers/timetable/timetable_export_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';

class ExportSubjectDialog extends StatefulWidget {
  final Subject subject;

  const ExportSubjectDialog({Key key, this.subject}) : super(key: key);

  @override
  State<ExportSubjectDialog> createState() => _ExportSubjectDialogState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Subject>('subject', subject));
  }
}

class _ExportSubjectDialogState extends State<ExportSubjectDialog> {
  AppLocalizations _loc;
  DeviceCalendarPlugin _deviceCalendarPlugin;

  List<Calendar> _calendars;
  Calendar _selectedCalendar;

  _ExportSubjectDialogState() {
    _deviceCalendarPlugin = DeviceCalendarPlugin();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_retrieveCalendars());
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(_loc.timetable_dialogs_export_subject_title),
      content: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        width: MediaQuery.of(context).size.height * 0.5,
        child: ListView.builder(
          itemCount: _calendars?.length ?? 0,
          itemBuilder: (context, index) => RadioListTile<Calendar>(
            title: Text(_calendars[index].name),
            activeColor: Color(_calendars[index].color),
            value: _calendars[index],
            groupValue: _selectedCalendar,
            onChanged: (newSelectedCalendar) {
              setState(() {
                _selectedCalendar = newSelectedCalendar;
              });
            },
            controlAffinity: ListTileControlAffinity.trailing,
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: Text(
            _loc.timetable_dialogs_export_subject_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        TextButton(
          child: Text(
            _loc.timetable_dialogs_export_subject_export,
            style: TextStyle(color: Theme.of(context).primaryColor),
            semanticsLabel: _loc.timetable_dialogs_export_subject_export,
          ),
          onPressed: () async => exportCalendar(widget.subject),
        )
      ],
    );
  }

  Future<void> exportCalendar(Subject subject) async {
    if (_calendars.isNotEmpty) {
      await _addEventToCalendar(subject);
    } else {
      Navigator.of(context).pop();
      unawaited(
        showSuccessOrFailureDialog(
          _loc.timetable_dialogs_export_subject_failed,
        ),
      );
    }
  }

  Future<void> _addEventToCalendar(Subject subject) async {
    for (final Occurrence occurrence in subject.occurrences) {
      final Event event =
          createEvent(subject, occurrence, _selectedCalendar.id);
      final createEventResult =
          await _deviceCalendarPlugin.createOrUpdateEvent(event);
      if (!createEventResult.isSuccess &&
          (createEventResult.data?.isNotEmpty ?? true)) {}
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
    unawaited(
      showSuccessOrFailureDialog(
        _loc.timetable_dialogs_export_subject_success,
      ),
    );
  }

  Future<void> _retrieveCalendars() async {
    try {
      var permissionsGranted = await _deviceCalendarPlugin.hasPermissions();
      if (permissionsGranted.isSuccess && !permissionsGranted.data) {
        permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
        if (!permissionsGranted.isSuccess || !permissionsGranted.data) {
          return;
        }
      }
      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      setState(() {
        _calendars = List.from(calendarsResult?.data);
        if (_calendars.isNotEmpty) {
          _selectedCalendar = _calendars[0];
        } else {
          Navigator.of(context).pop();
          showSuccessOrFailureDialog(
            _loc.timetable_dialogs_export_subject_failed,
          );
        }
      });
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while retrieving calendars.', error, stacktrace);
    }
  }

  Future<void> showSuccessOrFailureDialog(String text) async => showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(text),
          actions: <Widget>[
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text(_loc.timetable_dialogs_export_subject_okay),
            ),
          ],
        ),
      );
}
