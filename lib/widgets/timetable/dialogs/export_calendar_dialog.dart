import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/helpers/timetable/timetable_export_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ExportCalendarDialog extends StatefulWidget {
  const ExportCalendarDialog({Key key}) : super(key: key);

  @override
  _ExportCalendarDialogState createState() => _ExportCalendarDialogState();
}

class _ExportCalendarDialogState extends State<ExportCalendarDialog> {
  AppLocalizations _loc;
  DeviceCalendarPlugin _deviceCalendarPlugin;

  List<Calendar> _calendars;
  Calendar _selectedCalendar;
  List<Subject> _subjects;

  _ExportCalendarDialogState() {
    _deviceCalendarPlugin = DeviceCalendarPlugin();
  }

  @override
  initState() {
    super.initState();
    _retrieveCalendars();
  }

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
          itemBuilder: (BuildContext context, int index) {
            return RadioListTile<Calendar>(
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
            );
          },
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: Text(
            _loc.timetable_dialogs_export_calendar_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
            child: Text(
              _loc.timetable_dialogs_export_calendar_export,
              style: TextStyle(color: Theme.of(context).primaryColor),
            ),
            onPressed: () {
              exportCalendar();
            })
      ],
    );
  }

  void exportCalendar() async {
    if (_calendars.isNotEmpty) {
      await _addEventsToCalendar();
    } else {
      Navigator.of(context).pop();
      showSuccessOrFailureDialog(
        _loc.timetable_dialogs_export_calendar_error_no_calendar,
      );
    }
  }

  Future _addEventsToCalendar() async {
    TimetableState state = BlocProvider.of<TimetableBloc>(context).state;
    if (state is TimetableLoaded) {
      _subjects = state.subjects;
    }

    if (_subjects != null && _subjects.isNotEmpty) {
      for (Subject subject in _subjects) {
        for (Occurrence occurrence in subject.occurrences) {
          Event event = ExportHelper.createEvent(
              subject, occurrence, _selectedCalendar.id.toString());
          final createEventResult =
              await _deviceCalendarPlugin.createOrUpdateEvent(event);
          if (!createEventResult.isSuccess &&
              (createEventResult.data?.isNotEmpty ?? true)) {}
        }
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      showSuccessOrFailureDialog(
        _loc.timetable_dialogs_export_calendar_success,
      );
    } else {
      Navigator.of(context).pop();
      showSuccessOrFailureDialog(
        _loc.timetable_dialogs_export_calendar_error_no_subjects,
      );
    }
  }

  void _retrieveCalendars() async {
    try {
      var permissionsGranted = await _deviceCalendarPlugin.hasPermissions();
      if (permissionsGranted.isSuccess && !permissionsGranted.data) {
        permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
        if (!permissionsGranted.isSuccess || !permissionsGranted.data) {
          if (!mounted) return;
          Navigator.of(context).pop();
          showSuccessOrFailureDialog(
            _loc.timetable_dialogs_export_calendar_error_permission,
          );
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
            _loc.timetable_dialogs_export_calendar_error_no_calendar,
          );
        }
      });
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while retrieving calendars.', error, stacktrace);
    }
  }

  void showSuccessOrFailureDialog(String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(text),
          actions: <Widget>[
            TextButton(
                child: Text(_loc.timetable_dialogs_export_calendar_dialog_okay),
                onPressed: () {
                  Navigator.of(context).pop();
                }),
          ],
        );
      },
    );
  }
}
