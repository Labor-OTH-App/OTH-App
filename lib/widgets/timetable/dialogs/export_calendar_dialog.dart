import 'dart:async';

import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/helpers/timetable/timetable_export_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/timetable/subject.dart';

class ExportCalendarDialog extends StatefulWidget {
  const ExportCalendarDialog({Key key}) : super(key: key);

  @override
  State<ExportCalendarDialog> createState() => _ExportCalendarDialogState();
}

class _ExportCalendarDialogState extends State<ExportCalendarDialog> {
  _ExportCalendarDialogState() {
    _deviceCalendarPlugin = DeviceCalendarPlugin();
  }

  AppLocalizations _loc;
  DeviceCalendarPlugin _deviceCalendarPlugin;
  List<Calendar> _calendars;
  Calendar _selectedCalendar;
  List<Subject> _subjects;

  @override
  void initState() {
    super.initState();
    unawaited(_retrieveCalendars());
  }

  Future<void> exportCalendar() async {
    if (_calendars.isNotEmpty) {
      await _addEventsToCalendar();
    } else {
      Navigator.of(context).pop();
      unawaited(
        showSuccessOrFailureDialog(
          _loc.timetable_dialogs_export_calendar_error_no_calendar,
        ),
      );
    }
  }

  Future<void> _addEventsToCalendar() async {
    final state = BlocProvider.of<TimetableBloc>(context).state;
    if (state is TimetableLoaded) {
      _subjects = state.subjects;
    }

    if (_subjects != null && _subjects.isNotEmpty) {
      for (final subject in _subjects) {
        for (final occurrence in subject.occurrences) {
          final event = createEvent(subject, occurrence, _selectedCalendar.id);
          final createEventResult =
              await _deviceCalendarPlugin.createOrUpdateEvent(event);
          if (!createEventResult.isSuccess &&
              (createEventResult.data?.isNotEmpty ?? true)) {}
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
        unawaited(
          showSuccessOrFailureDialog(
            _loc.timetable_dialogs_export_calendar_success,
          ),
        );
      }
    } else {
      Navigator.of(context).pop();
      unawaited(
        showSuccessOrFailureDialog(
          _loc.timetable_dialogs_export_calendar_error_no_subjects,
        ),
      );
    }
  }

  Future<void> _retrieveCalendars() async {
    try {
      var permissionsGranted = await _deviceCalendarPlugin.hasPermissions();
      if (permissionsGranted.isSuccess && !permissionsGranted.data) {
        permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
        if (!permissionsGranted.isSuccess || !permissionsGranted.data) {
          if (mounted) {
            Navigator.of(context).pop();
            unawaited(
              showSuccessOrFailureDialog(
                _loc.timetable_dialogs_export_calendar_error_permission,
              ),
            );
          }
        }
      }
      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      setState(() {
        if (calendarsResult?.isSuccess == true) {
          _calendars = List.from(calendarsResult?.data);
          if (_calendars.isNotEmpty) {
            _selectedCalendar = _calendars[0];
          }
        }

        // Could not find calendars or encountered an error
        if (_calendars == null || _calendars.isEmpty) {
          Navigator.of(context).pop();
          showSuccessOrFailureDialog(
            _loc.timetable_dialogs_export_calendar_error_no_calendar,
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
              child: Text(_loc.timetable_dialogs_export_calendar_dialog_okay),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(_loc.timetable_dialogs_export_calendar_title),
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
            _loc.timetable_dialogs_export_calendar_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        TextButton(
          onPressed: exportCalendar,
          child: Text(
            _loc.timetable_dialogs_export_calendar_export,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        )
      ],
    );
  }
}
